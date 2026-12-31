# LOCALMIND
### Intelligence. Without limits.

**Project:** Offline AI Assistant for Android  
**Application:** Flutter + Dart  
**Native Runtime:** C++ / llama.cpp  
**Model Format:** GGUF  
**Database:** SQLite  
**Architecture:** Local-first, offline-capable  
**Primary Platform:** Android

---

# 1. PROJECT OVERVIEW

## 1.1 What is LocalMind?

LocalMind is a mobile application that allows users to download, manage, and run Large Language Models (LLMs) directly on their Android devices.

Instead of depending on cloud AI services, users can download compatible open-weight models and interact with them locally.

Users should be able to:

- Discover AI models from Hugging Face.
- Download different GGUF quantization variants.
- Run models directly on their smartphones.
- Have conversations without internet access.
- Understand images using compatible vision-language models.
- Manage multiple installed models.
- Monitor memory consumption and inference performance.
- Configure model execution settings.
- Maintain conversations and attachments locally.

The central idea is simple:

**A complete AI assistant that runs on your phone without requiring a cloud AI API.**

## 1.2 Main Objectives

1. Provide a dynamic model discovery experience.
2. Support multiple compatible GGUF models.
3. Perform local LLM inference using llama.cpp.
4. Support text and image understanding.
5. Make model downloading and management straightforward.
6. Provide transparent device compatibility information.
7. Give users control over inference performance.
8. Keep conversations and model data on-device.
9. Work without internet after models have been downloaded.

## 1.3 What Makes It Different?

Traditional AI applications send prompts to remote servers.

LocalMind follows a different approach:

- Model files are downloaded to the phone.
- Model inference happens locally.
- User prompts are processed on-device.
- Conversation history is stored locally.
- No remote AI inference API is required.

Internet connectivity is needed for model discovery and downloading, but not for local conversations.

---

# 2. TECHNOLOGY STACK

## 2.1 Frontend

**Flutter + Dart**

Responsibilities:
- Application UI.
- Navigation.
- Model discovery interface.
- Chat interface.
- Download management interface.
- Settings and configuration.
- Device performance dashboard.
- Local database integration.

Supporting packages:
- Riverpod — State management.
- GoRouter — Navigation.
- Drift — SQLite database abstraction.
- Dio — HTTP requests and downloads.
- Permission Handler — Android permissions where required.
- File Picker — File selection.
- Image Picker — Image selection.
- Path Provider — Application storage paths.

Use maintained, compatible package versions.

## 2.2 Native Inference Engine

**llama.cpp**

This is the core inference engine.

Responsibilities:
- Load GGUF model files.
- Tokenise prompts.
- Execute model inference.
- Generate responses.
- Stream generated tokens.
- Manage context.
- Configure CPU threads.
- Support available GPU backends.
- Handle compatible multimodal models.

Use a C++ native library built specifically for Android.

### Integration architecture

Flutter/Dart
    |
    | Dart FFI
    |
Native C ABI Wrapper
    |
    | C++ API
    |
llama.cpp
    |
    +---- CPU Backend
    |
    +---- Supported GPU Backend

Use a stable C ABI between Dart and C++.

Avoid exposing C++ classes directly through Dart FFI.

The native wrapper should provide functions for:

- Initialising the runtime.
- Loading a model.
- Unloading a model.
- Creating a conversation context.
- Tokenising prompts.
- Starting inference.
- Streaming generated tokens.
- Cancelling generation.
- Reading performance metrics.
- Releasing native resources.

Kotlin/JNI can be used for Android-specific functionality when necessary, such as lifecycle integration and platform storage operations.

## 2.3 Model Format

**GGUF**

All supported downloadable model files should use GGUF.

Examples of quantization variants:

- Q2
- Q3
- Q4
- Q5
- Q6
- Q8
- F16

Different quantizations trade model size and memory requirements against precision and output quality.

The application should inspect model metadata and supported runtime architecture rather than assuming every GGUF file is compatible.

## 2.4 Vision Support

Use llama.cpp multimodal support through its compatible multimodal components, including libmtmd where appropriate.

Vision models can require:

- Main GGUF model file.
- Corresponding projector file (mmproj).

Both files must be compatible with the model and runtime.

The application should not assume that every text GGUF model supports images.

## 2.5 Database

**SQLite + Drift**

Store:
- Conversations.
- Messages.
- Attachments metadata.
- Installed model metadata.
- Model preferences.
- Download records.
- Application settings.

Actual model files and large attachments should be stored in the filesystem, not inside SQLite database blobs.

## 2.6 Model Discovery

**Hugging Face Hub API**

Use dynamic model discovery rather than hardcoding a fixed model catalogue.

Important API routes:

Model search:
`/api/models`

Model details:
`/api/models/{owner}/{repo}`

Repository files:
`/api/models/{owner}/{repo}/tree/main`

Model file download:
`/resolve/main/{filename}`

The application should:

1. Search for repositories containing GGUF models.
2. Inspect repository metadata.
3. Retrieve available files.
4. Identify GGUF variants.
5. Identify possible projector files.
6. Extract file sizes and metadata.
7. Evaluate runtime compatibility.
8. Display compatible model variants.

Do not assume that every repository returned by Hugging Face is suitable for llama.cpp.

Use repository metadata, GGUF metadata and runtime compatibility checks.

An optional Hugging Face access token can be provided by the user for gated repositories.

Never embed a personal access token inside the APK.

---

# 3. APPLICATION NAVIGATION

The application has four main bottom navigation destinations:

1. Explore
2. Chat
3. Downloads
4. Settings

### Explore
Contains:
- Model catalogue.
- Search and filters.
- Model details.
- My Models.

### Chat
Contains:
- New conversations.
- Chat interface.
- Image understanding.
- Model selection.
- Chat history.

### Downloads
Contains:
- Active downloads.
- Queued downloads.
- Completed downloads.
- Download management.

### Settings
Contains:
- General settings.
- Device performance.
- Inference settings.
- Storage management.
- About and Privacy.

Some secondary screens open as routes, bottom sheets, dialogs or overlays rather than permanent bottom navigation destinations.

---

# 4. COMPLETE SCREEN SPECIFICATION

There are 17 primary screens.

## SCREEN 1 — WELCOME

Purpose:
Introduce LocalMind and explain its offline AI concept.

Components:
- LocalMind branding.
- Abstract processor illustration.
- Heading: Intelligence. Without limits.
- Description about private, on-device AI.
- Benefits:
  - Offline conversations.
  - Private local processing.
  - Choose your own models.
- Get Started button.

Working:
When the user taps Get Started, navigate to Device Compatibility.

No account registration should be required.

## SCREEN 2 — DEVICE COMPATIBILITY

Purpose:
Evaluate the device before recommending models.

Components:
- Device processor information.
- CPU architecture.
- Total RAM.
- Available storage.
- Android version.
- Compatibility summary.
- Continue button.

Working:
Retrieve available device information using Android APIs.

Evaluate:
- CPU architecture.
- Available memory.
- Storage availability.
- Supported inference backends.
- Runtime requirements.

Show a general device readiness assessment.

Important:
Compatibility should be evaluated per model and quantization, not as a universal guarantee.

A device can be ready for smaller models but unsuitable for larger models.

## SCREEN 3 — INITIAL SETUP

Purpose:
Configure the initial application experience.

Components:
- Light/Dark/System appearance.
- Default performance preference.
- Model recommendation preference.
- Privacy explanation.
- Finish Setup button.

Working:
Save preferences in local application settings.

Navigate to Explore after completion.

---

## SCREEN 4 — EXPLORE MODELS

Purpose:
Provide a dynamic catalogue of downloadable AI models.

Components:
- LocalMind app bar.
- Search shortcut.
- Device readiness indicator.
- Featured models.
- Model categories.
- Popular models.
- Text, Vision and Code categories.
- Model cards.

Each model card displays:
- Model name.
- Publisher.
- Model type.
- Parameter count.
- Quantization.
- Approximate file size.
- Compatibility status.

Working:

1. Fetch model information from Hugging Face.
2. Filter repositories containing GGUF files.
3. Retrieve model metadata.
4. Inspect available quantizations.
5. Estimate compatibility.
6. Display catalogue entries.

Use pagination and caching to avoid unnecessary API requests.

The catalogue must remain dynamic.

Do not hardcode the available model list.

## SCREEN 5 — SEARCH & FILTERS

Purpose:
Allow users to discover specific models.

Components:
- Search input.
- Model type filters.
- Parameter-size filters.
- Quantization filters.
- Device compatibility filters.
- Sorting.
- Matching model results.

Working:

Users can filter models by:

Model type:
- Text.
- Vision.
- Code.

Parameter size:
- Under 1B.
- 1B–3B.
- 3B–7B.
- 7B–13B.
- Above 13B.

Quantization:
- Q2 through Q8.
- F16.

Compatibility:
- Runs on device.
- Fits available RAM.
- CPU compatible.

Search should operate against the dynamic catalogue and should not require a backend server.

## SCREEN 6 — MODEL DETAILS

Purpose:
Provide complete information before downloading a model.

Components:
- Model name.
- Publisher.
- Description.
- Architecture.
- Parameter count.
- GGUF format.
- Runtime information.
- Compatibility assessment.
- Available quantizations.
- Model licence.
- Download action.

Working:

When a user opens a model:

1. Fetch repository details.
2. Inspect available GGUF files.
3. Read file sizes.
4. Identify compatible variants.
5. Estimate memory requirements.
6. Check available storage.
7. Display downloadable variants.

For vision models:
- Identify the main model file.
- Identify its compatible mmproj file.
- Calculate combined download size.
- Require both files where the runtime needs them.

The user selects a quantization and starts downloading.

## SCREEN 7 — DOWNLOADS MANAGER

Purpose:
Manage model downloads.

Components:
- Storage summary.
- Active downloads.
- Progress bars.
- Download speed.
- Remaining time.
- Pause/resume.
- Cancel.
- Download queue.
- Completed downloads.
- Retry failed downloads.

Working:

The download manager should support:

- Streaming downloads.
- Resumable downloads where the server supports HTTP range requests.
- Persistent download state.
- Progress tracking.
- Retry handling.
- Cancellation.
- File validation.
- Atomic file installation.

Recommended download flow:

1. Download to a temporary file.
2. Track progress.
3. Support interruption recovery.
4. Verify size and checksum when available.
5. Validate the resulting file.
6. Move the completed file to its permanent model directory.
7. Update the installed model database record.

Never treat an incomplete download as an installed model.

## SCREEN 8 — MY MODELS

Purpose:
Manage installed models.

Components:
- Installed model count.
- Total model storage.
- Model categories.
- Installed model list.
- Active model indicator.
- Model status.
- Use Model action.
- Model management menu.

Working:

Read installed model metadata from SQLite.

Check that the actual files still exist.

Allow users to:
- Load a model.
- Unload a model.
- View model details.
- Rename its local display name.
- Delete a model.

Before deleting a loaded model, unload it safely.

For multimodal models, manage the main model and projector file as a compatible installation group.

---

## SCREEN 9 — CHAT INTERFACE

Purpose:
Provide the main AI conversation experience.

Components:
- Chat header.
- Active model selector.
- On-device status.
- Conversation messages.
- Message composer.
- Attachment action.
- Suggested prompts.
- Message actions.
- Generation status.

Working:

When a user sends a message:

1. Validate that a compatible model is installed.
2. Load the model if necessary.
3. Prepare the conversation context.
4. Tokenise the prompt.
5. Pass tokens to llama.cpp.
6. Generate the response.
7. Stream tokens back into Flutter.
8. Save the completed message to SQLite.

The conversation must work without internet connectivity.

Support:
- New conversations.
- Multiple conversations.
- Streaming responses.
- Stop generation.
- Regenerate.
- Copy.
- Share.
- Message history.

The native runtime should expose a clear cancellation mechanism.

Do not block the Flutter UI thread during inference.

## SCREEN 10 — CHAT HISTORY

Purpose:
Access and manage previous conversations.

Components:
- Search conversations.
- Date-based groups.
- Conversation previews.
- Model information.
- Pinned chats.
- Image attachment indicators.
- Rename.
- Delete.
- Empty state.

Working:

Read conversations from SQLite.

Allow users to:
- Search titles and message content.
- Open previous conversations.
- Continue existing conversations.
- Rename conversations.
- Pin and unpin.
- Delete conversations.

Deleting a conversation should also handle its associated attachment files according to the application's data-retention rules.

## SCREEN 11 — IMAGE UNDERSTANDING

Purpose:
Allow users to ask questions about images using local vision models.

Components:
- Image picker.
- Camera action.
- Image preview.
- File information.
- Vision model readiness.
- Projector readiness.
- Suggested questions.
- Question input.
- Analysis status.
- Assistant result.

Working:

1. User selects an image.
2. Application validates its format and size.
3. User selects or loads a compatible vision model.
4. Verify the projector file.
5. Prepare the image for the multimodal runtime.
6. Process the image locally.
7. Pass the image and question to the model.
8. Stream the response.
9. Save the message and attachment metadata.

Example use cases:
- Describe an image.
- Extract text from an image.
- Explain a diagram.
- Identify objects.
- Understand screenshots.
- Ask questions about a photograph.

Important:
Image input must be implemented using compatible llama.cpp multimodal functionality. A text-only model cannot provide this capability simply by attaching an image.

## SCREEN 12 — MODEL SELECTION

Purpose:
Allow users to switch between installed models.

Components:
- Search installed models.
- Text/Vision/Code filters.
- Installed model list.
- Quantization.
- File size.
- Loaded status.
- Selected model indicator.
- Memory information.

Working:

When a user selects another model:

1. Check whether the current model is generating.
2. Stop or finish the current inference safely.
3. Release the previous model if necessary.
4. Check memory availability.
5. Load the selected model.
6. Initialise the required context.
7. Update the active model.
8. Return to the conversation.

If loading fails, show an error and provide recovery actions.

---

## SCREEN 13 — DEVICE PERFORMANCE

Purpose:
Show the device's current capability and inference performance.

Components:
- Device overview.
- Processor.
- CPU architecture.
- Total RAM.
- Available memory.
- Active model memory estimate.
- CPU activity where accessible.
- Inference speed.
- Context usage.
- Performance history.
- Warnings.

Working:

Collect information through Android APIs and native runtime metrics.

Display:
- Model loading status.
- Tokens per second.
- Generation duration.
- Context utilisation.
- Available memory.
- Runtime errors.

Clearly distinguish:
- Directly measured metrics.
- Native runtime estimates.
- Approximate values.

Do not promise unrestricted access to CPU utilisation, GPU utilisation or physical memory metrics on every Android device.

## SCREEN 14 — INFERENCE SETTINGS

Purpose:
Allow users to customise model execution.

Components:

Performance presets:
- Balanced.
- Faster.
- Higher Quality.

CPU:
- Automatic thread selection.
- Manual thread count.

GPU:
- GPU acceleration toggle.
- Backend availability.
- CPU fallback.

Context:
- 2K.
- 4K.
- 8K.
- 16K.
- Auto.

Generation:
- Temperature.
- Top-P.
- Top-K.
- Maximum output tokens.
- Repetition penalty.

Memory:
- Keep model loaded.
- Automatically unload inactive models.
- Inactivity timeout.

Working:

Store settings locally.

Translate user preferences into supported llama.cpp runtime parameters.

Validate settings against the selected model and device capabilities.

Do not expose settings that the runtime or model cannot support.

Changes should apply to new inference sessions or after the required runtime reinitialisation.

## SCREEN 15 — STORAGE MANAGEMENT

Purpose:
Manage all LocalMind storage.

Components:
- Device storage overview.
- LocalMind storage consumption.
- Installed model storage.
- Projector files.
- Conversation database.
- Attachments.
- Temporary downloads.
- Cache.
- Cleanup actions.

Working:

Maintain separate storage categories.

Allow users to:
- Delete installed models.
- Clear temporary files.
- Remove incomplete downloads.
- Review attachments.
- Clear cache.
- Inspect storage usage.

Before deleting anything, show the affected files and expected space recovery.

Do not delete conversation history when clearing model cache.

---

## SCREEN 16 — GENERAL SETTINGS

Purpose:
Centralised application configuration.

Components:

Appearance:
- Light.
- Dark.
- System.

Models:
- Default model.
- Last-used model.
- Performance preference.
- Automatic unloading.

Chat:
- Auto-save conversations.
- Show generation speed.
- Display timestamps.
- Confirm deletion.

Downloads:
- Resume interrupted downloads.
- Verify model files.
- Download notifications.
- Wi-Fi-only preference.

Notifications:
- Download completed.
- Download failed.
- Model loading.
- Storage warnings.

Privacy:
- Local data management.
- Permissions.
- Conversation management.

Advanced:
- Runtime diagnostics.
- Logging.
- Reset settings.

Working:

Use local settings storage.

Load settings when the application starts.

Update Riverpod state when the user changes preferences.

Persist changes and apply them to the appropriate services.

## SCREEN 17 — ABOUT & PRIVACY

Purpose:
Explain the application and its privacy architecture.

Components:
- LocalMind branding.
- Version.
- App description.
- Privacy principles.
- Technology stack.
- Open-source licences.
- Model-specific licence information.
- Legal information.

Working:

Display:
- App version.
- Build information.
- Technology acknowledgements.
- Runtime information.
- Licence notices.

Explain that:
- Inference happens locally.
- Conversations are stored locally.
- Internet is used for model discovery and downloads.
- Downloaded models have individual licences.

Avoid claiming that the application never communicates with the internet.

---

# 5. COMPLETE APPLICATION WORKFLOW

This section describes how all the screens work together.

## Workflow A — First-Time Setup

Welcome
   ↓
Device Compatibility
   ↓
Initial Setup
   ↓
Explore Models
   ↓
Select Model
   ↓
Model Details
   ↓
Choose Quantization
   ↓
Check Available Storage
   ↓
Download Model
   ↓
Verify Model Files
   ↓
Install Model
   ↓
My Models
   ↓
Load Model
   ↓
Chat Interface

The user should not need an account to complete this process.

## Workflow B — Discovering and Downloading Models

Explore Models
   ↓
Search and Filters
   ↓
Hugging Face API
   ↓
Retrieve Repository Information
   ↓
Inspect GGUF Files
   ↓
Check Runtime Compatibility
   ↓
Model Details
   ↓
Choose Quantization
   ↓
Download Manager
   ↓
Temporary File
   ↓
Verify Download
   ↓
Install Model
   ↓
My Models

The catalogue should be dynamically populated.

Do not automatically download every quantization variant.

## Workflow C — Local Text Conversation

Open Chat
   ↓
Select Installed Model
   ↓
Check Model Status
   ↓
Load Model
   ↓
Initialise Context
   ↓
Enter Prompt
   ↓
Tokenisation
   ↓
llama.cpp Inference
   ↓
Stream Response
   ↓
Display Response
   ↓
Save Conversation to SQLite

Internet is not required for this workflow.

## Workflow D — Image Understanding

Open Chat
   ↓
Attach Image
   ↓
Check Active Model
   ↓
Vision Model Available?
   ↓
Check Projector File
   ↓
Prepare Image
   ↓
Multimodal Inference
   ↓
Stream Response
   ↓
Save Conversation and Attachment Metadata

If a compatible vision model is missing, direct the user to Explore Vision Models.

## Workflow E — Switching Models

Open Model Selector
   ↓
Choose Installed Model
   ↓
Check Current Inference
   ↓
Stop or Finish Generation
   ↓
Unload Previous Model if Needed
   ↓
Check Available Memory
   ↓
Load New Model
   ↓
Update Active Model
   ↓
Continue Conversation

Preserve conversation history when switching models.

## Workflow F — Offline Usage

Internet unavailable
   ↓
Open LocalMind
   ↓
Read Installed Models
   ↓
Open Previous Conversation
   ↓
Load Local Model
   ↓
Generate Response
   ↓
Save Locally

Model discovery, remote metadata refresh and downloads may be unavailable, but existing local functionality must remain usable.

---

# 6. DATABASE DESIGN

Use SQLite with Drift.

Recommended tables:

## models

- id
- repository_id
- model_name
- publisher
- architecture
- parameter_count
- model_type
- local_model_path
- quantization
- file_size
- installed_at
- last_used_at
- is_installed
- is_loaded

## model_files

- id
- model_id
- filename
- file_path
- file_type
- file_size
- checksum
- download_status

This table should support multiple files belonging to one installation, including projector files.

## conversations

- id
- title
- active_model_id
- created_at
- updated_at
- is_pinned

## messages

- id
- conversation_id
- role
- content
- created_at
- generation_duration
- token_count

## attachments

- id
- message_id
- file_path
- filename
- mime_type
- file_size

## downloads

- id
- repository_id
- model_id
- filename
- download_url
- temporary_path
- final_path
- total_bytes
- downloaded_bytes
- status
- created_at
- updated_at

## app_settings

- key
- value
- updated_at

## inference_settings

- id
- model_id
- cpu_threads
- context_length
- temperature
- top_p
- top_k
- max_tokens
- repetition_penalty
- gpu_enabled
- performance_preset

Use migrations for future database changes.

Do not store entire model files in SQLite.

---

# 7. MODEL DOWNLOAD ARCHITECTURE

The model download system should be independent from the UI.

Suggested components:

ModelDiscoveryService
- Searches Hugging Face.
- Retrieves repositories.
- Reads repository files.
- Extracts model information.

ModelCompatibilityService
- Checks runtime support.
- Evaluates architecture.
- Checks model type.
- Estimates device suitability.

ModelDownloadManager
- Starts downloads.
- Tracks progress.
- Pauses and resumes.
- Cancels downloads.
- Retries failures.

ModelInstallationService
- Validates files.
- Verifies checksums where available.
- Moves completed files.
- Registers installed models.

ModelStorageService
- Tracks model locations.
- Calculates storage usage.
- Deletes models safely.

Keep these responsibilities separate.

---

# 8. NATIVE INFERENCE ARCHITECTURE

Flutter must not execute inference directly.

Recommended structure:

Flutter UI
   |
Riverpod Providers
   |
Chat Repository
   |
Inference Service
   |
Dart FFI
   |
C ABI Wrapper
   |
llama.cpp
   |
CPU / Supported GPU Backend

The C++ layer should manage:

- Runtime initialisation.
- Model loading.
- Model unloading.
- Context creation.
- Prompt processing.
- Token generation.
- Streaming.
- Cancellation.
- Performance metrics.
- Memory cleanup.

Important implementation rules:

1. Do not run expensive inference on the Flutter UI thread.
2. Avoid loading multiple large models simultaneously.
3. Release native memory properly.
4. Handle cancellation safely.
5. Keep FFI interfaces simple and stable.
6. Validate model compatibility before loading.
7. Use CPU execution as the initial baseline.
8. Add GPU acceleration only for supported Android configurations.

---

# 9. MULTIMODAL ARCHITECTURE

Vision inference should be a separate capability from ordinary text inference.

Suggested structure:

Vision Input
   |
Image Validation
   |
Vision Model Compatibility Check
   |
GGUF Model + Projector Validation
   |
Image Preprocessing
   |
Multimodal Runtime
   |
llama.cpp / libmtmd
   |
Generated Text Response

The application should support a capability-based model registry.

For example:

Text model:
- Text generation.
- Conversation.

Vision model:
- Text generation.
- Image understanding.
- Conversation with images.

Code model:
- Text generation.
- Code assistance.

Do not infer capabilities from model names alone.

---

# 10. STORAGE STRUCTURE

Use application-private storage by default.

Suggested directory structure:

LocalMind/
│
├── models/
│   ├── model-id-1/
│   │   ├── model.gguf
│   │   └── metadata.json
│   │
│   └── model-id-2/
│       ├── model.gguf
│       ├── mmproj.gguf
│       └── metadata.json
│
├── downloads/
│   ├── temporary/
│   └── queue/
│
├── attachments/
│
├── cache/
│
└── database/
    └── localmind.sqlite

Use platform-supported application storage paths rather than assuming a fixed filesystem location.

The directory structure is a logical organisation, not a requirement to expose these files to other applications.

---

# 11. ERROR HANDLING

The application must handle the following states.

## Model Loading Failure
- Display the error.
- Release partially allocated resources.
- Allow retry.
- Provide troubleshooting information.

## Out of Memory
- Stop inference safely.
- Release temporary resources.
- Explain the memory issue.
- Recommend a smaller quantization or model.

## Download Failure
- Preserve partial data when resumable.
- Retry when appropriate.
- Display the reason.
- Allow cancellation.

## Insufficient Storage
- Calculate required space.
- Compare available space.
- Suggest storage management.

## Missing Projector File
- Explain that the selected vision model is incomplete.
- Offer to download the required compatible projector.

## Unsupported Model
- Explain that the model architecture or file is unsupported.
- Do not attempt to load incompatible files blindly.

## Runtime Crash
- Restore application state.
- Mark the model as unloaded.
- Clean up temporary native resources where possible.
- Allow recovery without losing saved conversations.

## No Internet
- Keep local chat functional.
- Disable remote catalogue refresh and downloads.
- Display an appropriate offline indicator.

---

# 12. SECURITY AND PRIVACY

LocalMind follows a local-first architecture.

Requirements:

- No mandatory user account.
- No cloud inference API.
- No conversation upload.
- No personal access token embedded in the APK.
- Secure handling of optional user-provided Hugging Face tokens.
- Validate downloaded model files.
- Use application-private storage.
- Request permissions only when needed.
- Keep sensitive information out of diagnostic logs.

Internet requests should be limited to features that actually require them, such as Hugging Face discovery and downloads.

---

# 13. DESIGN SYSTEM

Visual direction: Warm Titanium.

The design should feel premium, minimal, technical and approachable.

## Dark Theme

| Token | Colour |
|---|---|
| Background | #171717 |
| Surface | #202020 |
| Elevated | #292929 |
| Primary | #D6B77A |
| Primary Soft | #3B3220 |
| Secondary | #B9B9B9 |
| Text | #F5F5F5 |
| Muted | #A3A3A3 |
| Border | #353535 |

## Light Theme

| Token | Colour |
|---|---|
| Background | #F6F5F2 |
| Surface | #FFFFFF |
| Elevated | #F0EEE9 |
| Primary | #A98745 |
| Primary Soft | #F3EBDD |
| Secondary | #626262 |
| Text | #1B1B1B |
| Muted | #777777 |
| Border | #E4E1DA |

## Semantic Colours

- Success: #42A879
- Warning: #D6A34C
- Error: #D96B65
- Information: #719BCB

## Typography

Primary: Inter.

Technical values and code: JetBrains Mono.

- Screen heading: 28px.
- Section heading: 22px.
- Card title: 16px.
- Body: 14px.
- Secondary: 12px.
- Metadata: 11px.

## Spacing

4px spacing system:

4, 8, 12, 16, 20, 24, 32, 40, 48.

## Components

- Screen padding: 20px.
- Card radius: 14–20px.
- Button height: 48px.
- Input height: 50px.
- Bottom sheet radius: 24px.
- Icon size: 20–24px.
- Bottom navigation: 64–72px.

Use minimal gold accents, neutral surfaces and subtle borders.

Avoid excessive gradients, glowing effects, neon colours and unnecessary glassmorphism.

All screens must support both light and dark themes.

---

# 14. DEVELOPMENT ROADMAP

Implement the project in stages.

## Phase 1 — Flutter Foundation

- Create Flutter project.
- Configure Android build.
- Configure theme system.
- Set up Riverpod.
- Set up GoRouter.
- Create reusable components.
- Create the four-tab navigation.
- Implement onboarding.

Deliverable: Working application shell.

## Phase 2 — Local Database

- Configure Drift.
- Create database tables.
- Implement repositories.
- Save settings.
- Save conversations.
- Save model metadata.

Deliverable: Persistent local application data.

## Phase 3 — Hugging Face Integration

- Implement model search.
- Implement repository details.
- Retrieve GGUF files.
- Parse model metadata.
- Identify quantizations.
- Identify projector files.
- Implement compatibility filtering.

Deliverable: Dynamic model catalogue.

## Phase 4 — Download Manager

- Implement streaming downloads.
- Implement progress tracking.
- Add pause/resume where supported.
- Add cancellation.
- Add retry.
- Add checksum verification.
- Implement model installation.

Deliverable: Working model download and installation system.

## Phase 5 — llama.cpp Integration

- Build llama.cpp for Android.
- Create the C++ wrapper.
- Define the C ABI.
- Connect Dart FFI.
- Implement model loading.
- Implement model unloading.
- Implement token generation.
- Implement streaming.
- Implement cancellation.

Deliverable: First locally running LLM.

## Phase 6 — Chat System

- Build conversation interface.
- Add message persistence.
- Implement streaming UI.
- Add conversation history.
- Add model switching.
- Add generation controls.

Deliverable: Complete offline text assistant.

## Phase 7 — Vision Support

- Integrate compatible multimodal runtime.
- Implement projector management.
- Implement image selection.
- Implement preprocessing.
- Connect image input to inference.
- Save image attachments.

Deliverable: Local image understanding.

## Phase 8 — Performance & Storage

- Device compatibility checks.
- Memory monitoring.
- Runtime metrics.
- Inference configuration.
- Storage management.
- Automatic unloading.
- Error handling.

Deliverable: Complete device management system.

## Phase 9 — Finalisation

- Complete settings.
- Complete privacy information.
- Test light and dark themes.
- Test offline operation.
- Test download interruptions.
- Test runtime failures.
- Profile memory usage.
- Test different Android architectures and devices.
- Build release APK.

Deliverable: Release-ready application.

---

# 15. FINAL PRODUCT EXPECTATION

When complete, LocalMind should allow a user to:

1. Install the application.
2. Check device compatibility.
3. Explore available AI models.
4. Find a model using filters.
5. Select a compatible GGUF quantization.
6. Download and install it.
7. Load it into the local inference runtime.
8. Start an AI conversation.
9. Use image understanding with compatible vision models.
10. Switch between installed models.
11. Manage previous conversations.
12. Monitor device performance.
13. Configure inference behaviour.
14. Manage storage and installed models.
15. Continue using the application without internet access.

**The ultimate objective: A self-contained, privacy-focused AI assistant running directly on Android, with dynamic model discovery and no mandatory cloud AI dependency.**