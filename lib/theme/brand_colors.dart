import 'package:flutter/material.dart';

// ── Primary accent ───────────────────────────────────────────────────────────
const Color kPrimaryBlue = Color(0xFF7AAAD0);

// ── Hero gradient (used on all page headers) ─────────────────────────────────
const Color kGradientStart = Color(0xFFB3E5FC);
const Color kGradientEnd = Color(0xFFF8BBD0);
const LinearGradient kHeroGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [kGradientStart, kGradientEnd],
);

// ── Typography colors ────────────────────────────────────────────────────────
const Color kDeepNavy = Color(0xFF1E3A5F);
const Color kSubtitleGrey = Color(0xFF64748B);

// ── Backgrounds ──────────────────────────────────────────────────────────────
const Color kPrimaryBackground = Color(0xFFFFFFFF);
const Color kPrimaryText = Color(0xFF2D2D2D);
const Color kSecondaryText = Color(0xFF7A7A7A);

// ── Semantic colors ──────────────────────────────────────────────────────────
const Color kSuccess = Color(0xFF81C784);
const Color kError = Color(0xFFE57373);
const Color kWarning = Color(0xFFF9CF58);

// ── Accent / decorative ──────────────────────────────────────────────────────
const Color kAccentPink = Color(0xFFF8BBD0);
const Color kAccentBeige = Color(0xFFE8D7C3);
