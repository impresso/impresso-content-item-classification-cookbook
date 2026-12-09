#!/usr/bin/env python3
"""
Lightweight floret-based obituary / death-notice classifier adapter for
impresso-content-item-classification-cookbook.

Loads a floret supervised .bin model either from a local file path or from
Hugging Face Hub (pinned by revision), and returns {"label": "ob"|"non-ob", "score": float}.
"""

from __future__ import annotations

import logging
import re
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence

log = logging.getLogger(__name__)

WS_RE = re.compile(r"\s+")
DEFAULT_OB_VALUE = "ob"
DEFAULT_NON_OB_VALUE = "non-ob"


def normalize_text(text: str) -> str:
    """Minimal whitespace normalization preserving case, punctuation, and †."""
    return WS_RE.sub(" ", text).strip()


class FloretObituaryClassifier:
    """Pure floret text classifier for death notices / obituaries."""

    def __init__(
        self,
        model_path: Optional[str] = None,
        model_id: Optional[str] = None,
        revision: Optional[str] = None,
        filename: str = "model.bin",
        threshold: float = 0.5,
        min_chars: int = 50,
        min_alpha_chars: int = 50,
        min_alpha_ratio: float = 0.65,
        allowed_languages: Optional[Sequence[str]] = ("de", "fr", "lb"),
    ) -> None:
        try:
            import floret  # type: ignore
        except Exception as exc:  # pragma: no cover
            raise RuntimeError(
                "Could not import floret. Install with: pip install floret"
            ) from exc

        resolved_path = self._resolve_model_path(model_path, model_id, revision, filename)
        log.info("Loading floret obituary classifier from %s", resolved_path)
        self.model = floret.load_model(resolved_path)
        self.threshold = float(threshold)
        self.min_chars = int(min_chars)
        self.min_alpha_chars = int(min_alpha_chars)
        self.min_alpha_ratio = float(min_alpha_ratio)
        self.allowed_languages = (
            {lg.strip().lower() for lg in allowed_languages if lg and lg.strip()}
            if allowed_languages
            else None
        )

    @staticmethod
    def _resolve_model_path(
        model_path: Optional[str],
        model_id: Optional[str],
        revision: Optional[str],
        filename: str,
    ) -> str:
        if model_path:
            p = Path(model_path)
            if not p.exists():
                raise FileNotFoundError(f"Obituary model file not found: {model_path}")
            return str(p)

        if model_id:
            try:
                from huggingface_hub import hf_hub_download  # type: ignore
            except Exception as exc:  # pragma: no cover
                raise RuntimeError(
                    "Could not import huggingface_hub to download obituary model."
                ) from exc
            return str(
                hf_hub_download(
                    repo_id=model_id,
                    filename=filename,
                    revision=revision,
                )
            )

        raise ValueError("Either model_path or model_id must be provided for FloretObituaryClassifier.")

    def predict_one(self, text: str, lang: Optional[str] = None) -> Optional[Dict[str, Any]]:
        if self.allowed_languages is not None:
            if not lang or lang.strip().lower() not in self.allowed_languages:
                return None

        norm = normalize_text(text)
        if not norm or len(norm) < self.min_chars:
            return None

        non_ws = sum(1 for c in norm if not c.isspace())
        alpha = sum(1 for c in norm if c.isalpha())
        if alpha < self.min_alpha_chars or non_ws == 0 or (alpha / non_ws) < self.min_alpha_ratio:
            return None

        # Use C++ binding directly to avoid floret/NumPy 2.0 np.array(..., copy=False) bug
        preds = self.model.f.predict(norm, 2, 0.0, "\n")
        prob = 0.0
        for pv, lbl in preds:
            if lbl == "__label__1":
                prob = float(pv)
                break
        label = DEFAULT_OB_VALUE if prob >= self.threshold else DEFAULT_NON_OB_VALUE
        return {"label": label, "score": round(prob, 4)}

    def predict_batch(
        self,
        texts: Sequence[str],
        langs: Optional[Sequence[Optional[str]]] = None,
    ) -> List[Optional[Dict[str, Any]]]:
        if langs is None:
            return [self.predict_one(t) for t in texts]
        return [self.predict_one(t, lg) for t, lg in zip(texts, langs)]
