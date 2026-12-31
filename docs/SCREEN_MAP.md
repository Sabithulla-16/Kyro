# LocalMind — Screen Map

All 17 primary screens plus required auxiliary states/sheets/dialogs.

| Spec # | Screen Name | Stitch Screen ID | Reference Dir | Flutter Route | Widget File | Status | States Covered |
|--------|-------------|------------------|---------------|---------------|-------------|--------|----------------|
| 1 | Welcome | `d16bf1e92628463f9db2112fe317986c` | `design/stitch/01-welcome/` | `/welcome` | `lib/features/onboarding/presentation/welcome_screen.dart` | Planned | Default, dark/light, hero illustration |
| 2 | Device Compatibility | `1c10c92060ba4283a3035366b4a1ec19` | `design/stitch/02-device-compatibility/` | `/compatibility` | `lib/features/onboarding/presentation/device_compatibility_screen.dart` | Planned | Loading, ready, limited, unsupported, error |
| 3 | Initial Setup | `440052b8e11c4eacaeec053f755783eb` | `design/stitch/03-initial-setup/` | `/setup` | `lib/features/onboarding/presentation/initial_setup_screen.dart` | Planned | Light/Dark/System, performance preset, save |
| 4 | Explore Models | `c11fc040efb942ccb72b7f81dc1c37e3` | `design/stitch/04-explore-models/` | `/explore` | `lib/features/discovery/presentation/explore_models_screen.dart` | Planned | Loading, loaded, empty, error, offline, pagination |
| 5 | Search and Filters | `dada722b33594caaa3e6c1faff63e5ff` | `design/stitch/05-search-and-filters/` | `/explore/search` | `lib/features/discovery/presentation/search_filters_screen.dart` | Planned | Idle, loading, results, empty, error, offline |
| 6 | Model Details | `24e32ea258ea4ed99fb524eff65a93da` | `design/stitch/06-model-details/` | `/explore/model/:owner/:repo` | `lib/features/discovery/presentation/model_details_screen.dart` | Planned | Loading, loaded, gated notice, vision+mmproj, error, offline |
| 7 | Downloads Manager | `4cb040c73e7d4c90a8ea43ab17e96908` (shared) | `design/stitch/07-models-and-downloads/` | `/downloads` | `lib/features/downloads/presentation/downloads_manager_screen.dart` | Planned | Active, queued, paused, verifying, completed, failed, empty, storage warning |
| 8 | My Models | `4cb040c73e7d4c90a8ea43ab17e96908` (shared) | `design/stitch/07-models-and-downloads/` | `/models` | `lib/features/models/presentation/my_models_screen.dart` | Planned | Loading, loaded, empty, active/loaded, missing projector, rename, delete |
| 9 | Chat | `e03c6f9e3cba4e8db63a009f74c65a93` | `design/stitch/09-chat/` | `/chat` | `lib/features/chat/presentation/chat_screen.dart` | Planned | Empty/no model, suggested prompts, loading model, streaming, stopped, error, offline, attachment review |
| 10 | Chat History | `c1b6ede858d7414f8c472a380acc7bfa` | `design/stitch/10-chat-history/` | `/chat/history` | `lib/features/chat/presentation/chat_history_screen.dart` | Planned | Loading, grouped by date, pinned, search, empty, rename, delete |
| 11 | Image Understanding | `1194c0053e9a4f1fa4c5ca5634514eff` | `design/stitch/11-image-understanding/` | `/chat/vision` | `lib/features/vision/presentation/image_understanding_screen.dart` | Planned | No image, preview, missing vision model, missing projector, analyzing, result, error |
| 12 | Model Selection | `773fe31cddd948d9976022f27407ad3d` | `design/stitch/12-model-selection/` | `/chat/select-model` | `lib/features/models/presentation/model_selection_screen.dart` | Planned | Search, filters, loaded indicator, switching, load error, OOM, empty |
| 13 | Device Performance | `076617d7b8b740eb8eede4bb9a169905` | `design/stitch/13-device-performance/` | `/settings/performance` | `lib/features/performance/presentation/device_performance_screen.dart` | Planned | Idle, active inference metrics, warnings, measured vs estimate badges |
| 14 | Inference Settings | `d25fbaa25c964aa08c30a1dffadde55f` | `design/stitch/14-inference-settings/` | `/settings/inference` | `lib/features/settings/presentation/inference_settings_screen.dart` | Planned | Presets, CPU threads, GPU toggle, context length, sampling, auto-unload |
| 15 | Storage Management | `2e0291e0026a4f0f923f4bd5435e007c` | `design/stitch/15-storage-management/` | `/settings/storage` | `lib/features/storage/presentation/storage_management_screen.dart` | Planned | Loading, category breakdown, cleanup, delete confirmation, error |
| 16 | General Settings | `54f521f4d7c24e94aee41a9af6f868c2` | `design/stitch/16-general-settings/` | `/settings` | `lib/features/settings/presentation/general_settings_screen.dart` | Planned | Appearance, models, chat, downloads, HF token, notifications, privacy, advanced |
| 17 | About and Privacy | `9d0a612db75d48018d088515c79e4d12` | `design/stitch/17-about-and-privacy/` | `/settings/about` | `lib/features/settings/presentation/about_privacy_screen.dart` | Planned | Version, stack, privacy principles, open-source licences |

## Auxiliary Screens, Sheets & Dialogs

| State / Flow | Flutter Component / Route | Status | Notes |
|--------------|---------------------------|--------|-------|
| Splash & startup recovery | `/splash` (`lib/features/onboarding/presentation/splash_screen.dart`) | Planned | Built in Flutter matching Warm Titanium; checks onboarding & recovers interrupted state |
| Hugging Face token entry | `HfTokenSheet` (`lib/features/settings/presentation/hf_token_sheet.dart`) | Planned | Add, test against `/api/whoami-v2`, remove; stored in secure storage |
| Gated model & licence notice | `GatedModelNoticeSheet` (`lib/features/discovery/presentation/widgets/gated_model_notice_sheet.dart`) | Planned | Explains HF token & licence acceptance requirement |
| Model loading progress & failure | `ModelLoadOverlay` (`lib/core/widgets/model_load_sheet.dart`) | Planned | Progress bar, stage text, retry & diagnostics on failure |
| Out of memory & unsupported model | `CompatibilityAlertDialog` (`lib/core/widgets/error_dialogs.dart`) | Planned | Explains estimate vs available RAM; suggests smaller quant |
| Missing projector file | `MissingProjectorDialog` (`lib/core/widgets/error_dialogs.dart`) | Planned | Offers to open model details / download matching `mmproj` |
| Delete confirmation | `ConfirmDeleteSheet` (`lib/core/widgets/confirm_delete_sheet.dart`) | Planned | Lists affected files and exact space recovered |
| Attachment review | `AttachmentReviewSheet` (`lib/features/vision/presentation/widgets/attachment_review_sheet.dart`) | Planned | Preview image, dimensions, size, remove/replace |
| Runtime diagnostics & logs | `/settings/diagnostics` (`lib/features/settings/presentation/diagnostics_screen.dart`) | Planned | Real runtime info, sanitized ring-buffer logs, copy/clear |
| Open-source licences | `/settings/licences` (`lib/features/settings/presentation/licences_screen.dart`) | Planned | Flutter `LicenseRegistry` + llama.cpp / font acknowledgements |
| Permission explanation & denied | `PermissionDialog` (`lib/core/widgets/permission_dialog.dart`) | Planned | Camera/photos/notifications rationale + open app settings |
| Loading / empty / error / offline | `StateView` (`lib/core/widgets/state_view.dart`) | Planned | Shared Warm Titanium state widget used by every data screen |

## Assets Saved from Stitch

- `design/stitch/00-processor-illustration/screenshot.png` — Hero microchip artwork (`18541fe95c9c4dcc8a8b05405742df7b`), bundled into `assets/images/processor_hero.png` for the Welcome screen.
