# LocalMind — UI Audit (Step 1)

Audit performed against `docs/SPECS.md` §13 (Warm Titanium), `docs/SCREEN_MAP.md`, Stitch references under `design/stitch/`, and current `lib/` implementation on POCO `2201117PI` (`IVZDSSRKIVJRAUCA`, Android 13, `arm64-v8a`).

## Cross-Cutting Issues

1. **Icons**: Every screen uses legacy `Icons.*` (Material Icons) with mixed `outlined`/`rounded` weights and inconsistent sizes (14–40 px). **Fix**: Install `lucide_icons_flutter` and centralize every icon inside `lib/core/theme/app_icons.dart` (consistent 20–24 px sizes, uniform Lucide stroke).
2. **Launcher Icon & Splash Screen**:
   - Android launcher icon is still the default Flutter logo (`mipmap-*/ic_launcher.png`). **Fix**: Generate crisp Warm Titanium adaptive + monochrome/themed Android vector launcher icons (`res/drawable/ic_launcher_foreground.xml`, `ic_launcher_background.xml`, `mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_round.xml`).
   - Splash screen transitions immediately (`context.go('/explore')` as soon as DB recovery completes). **Fix**: Hold a refined animated Warm Titanium splash screen for **2.5 seconds** (2–3 s requirement) while recovering startup state in parallel, respecting `MediaQuery.disableAnimationsOf(context)`.
3. **Motion & Reduced Motion**: No explicit reduced-motion check or standardized 150–250 ms page/tab transitions. **Fix**: Add `AppMotion` tokens (180 ms / 220 ms) and respect `MediaQuery.disableAnimationsOf(context)`.
4. **Shared Components & Loading States**: `StateView.loading` uses a plain spinner everywhere instead of polished skeleton cards on list screens. **Fix**: Add `LoadingSkeletonList` in `lib/core/widgets/loading_skeleton.dart`.
5. **Hardcoded Tokens**: Minor hardcoded durations, paddings, and colours (`Colors.white` on destructive buttons, `6`/`10` magic numbers). **Fix**: Route through `AppPalette`, `AppSpacing`, `AppRadii`, and `AppMotion`.
6. **Touch Targets & Contrast**: Several compact icon buttons in Chat and Downloads fall below 48 dp hit targets. **Fix**: Ensure minimum 48×48 dp interactive targets on composer and action buttons.

## Per-Screen Audit (Priority Order)

| Screen | Status / Issues Found |
|--------|-----------------------|
| **9. Chat** | User message bubble only renders text (`[Image attached: <name>]`) instead of the **actual image preview** alongside the question. Message stream lacks smooth auto-scroll without jumping. Needs Lucide icons and 48 dp composer buttons. |
| **4. Explore Models** | Good layout after removing top-right tune icon, but uses Material icons and spinner loading. Each card should clearly show **device suitability badge** (`Fits device`, `Tight RAM`, `Too large`) derived from device RAM. |
| **5. Search & Filters** | Defaults to hiding models outside `Mobile Fit` bucket. **Requirement**: Show **all** matching models in Search (`_paramBucket = 'all'` by default) and show a clear **suitability indicator** on each model card for this device. |
| **6. Model Details** | Uses Material icons; variant cards and metadata section need Lucide icons and clearer compatibility hierarchy. |
| **7. Downloads Manager** | Uses Material icons and plain text stats; needs Lucide icons, cleaner progress styling, and 48 dp action buttons. |
| **8. My Models** | Uses Material icons; needs Lucide icons, active indicator polish, and consistent card spacing. |
| **1–3. Onboarding (Splash, Welcome, Compatibility, Setup)** | Splash finishes instantly instead of 2–3 s. All onboarding screens use Material icons. Welcome hero and typography look strong. |
| **10–17. History, Vision, Select Model, Performance, Inference, Storage, Settings, About, Diagnostics, Licences** | Consistent Warm Titanium surfaces, but all icons are legacy Material Icons and some buttons/rows need uniform 20–24 px Lucide icons and better subtle transitions. |

## Logic Notes (Not Changed per Rules)
- Native `llama.cpp` `libmtmd` pixel encoding for vision inference remains a separate C++ task (tracked outside UI polish). The UI now stores and displays the real attached image preview along with the user's question in Chat.
