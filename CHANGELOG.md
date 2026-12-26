# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.0] - 2026-12-26

### Added
- **Voters hear when a request ships.** Requests the user voted for appear in "My feedback" once they ship, with an unread badge. They are marked *You voted*, show the status history, and have no reply box. `MyFeedbackItem.relation` and `ThreadDetail.relation` are `FeedbackRelation.submitted` or `.voted`.
- **Fix ready / Available to you.** When your team says which version has a fix, the thread shows whether this user has it yet: "Fix ready in 2.4.1" with an **Update** button that opens the App Store or Google Play, or "Available to you". The badge is raised again the first time they open the updated app. Headless: `MyFeedbackItem.fix` and `ThreadDetail.fix` (`FixInfo {state, version, platform, storeUrl}`), `null` when no version was given.
- `FixAvailable` live event: the version the user runs now has a fix they were waiting for. `StatusChanged.fix` says whether a shipped fix has reached them. Both have their own in-app banner text.
- `ThreadDetailView.openUrl` to open the store page yourself.

### Changed
- **Breaking for exhaustive switches:** `FeedbackOSEvent` is sealed and has a new subtype. Add a `FixAvailable` case (or a default) where you `switch` on events.
- The app's version, build number and platform are sent with every request (`X-FeedbackOS-App-Version`, `X-FeedbackOS-App-Build`, `X-FeedbackOS-Platform`), not only with reports, so the server knows which version the user is on.
- Unread requests that shipped are labelled "New update" instead of "New reply".

## [0.2.0] - 2026-12-11

### Added
- **Public board on the web.** `FeedbackOS.instance.openPublicBoard()` opens the app's hosted board (`https://<app>.feedbackos.dev`) in the external browser, signed in as the current end user through a one-time link from `POST /v1/sdk/board-handoff` (5-minute expiry, single use). If the link can't be created, the plain board URL opens instead.
- `getPublicBoardUrl()` returns the shareable board URL, or `null` when the board isn't published. `createPublicBoardLink()` returns the signed `BoardHandoff` for apps that open URLs themselves.
- `SdkConfig.publicBoard` (`SdkPublicBoardConfig {enabled, url}`), read from the `public_board` field of the SDK config. Treated as disabled when absent.
- New dependency: `url_launcher`.

## [0.1.2] - 2026-11-25

### Added
- **Live notifications** over a WebSocket (`GET /v1/sdk/me/stream`), gated by the new `realtime.enabled` field in the SDK config (treated as disabled when absent):
  - `FeedbackOS.instance.events`: a broadcast `Stream<FeedbackOSEvent>` (`ReplyReceived`, `StatusChanged`) that survives reconnects.
  - `FeedbackOS.instance.unreadCount` (`ValueListenable<int>`), reconciled with the server on every (re)connect and after threads are read.
  - `FeedbackOS.instance.isLiveConnected` (`ValueListenable<bool>`).
  - Lifecycle-aware connection (foreground only), a 45s text ping, and exponential backoff with jitter (1s to 5min; 5min on HTTP 503/401).
  - Optional in-app banner (`showInAppNotificationBanner`, default `false`). Tapping it opens the thread.
- New options: `liveNotifications` (default `true`), `showInAppNotificationBanner` (default `false`), `navigatorKey`.
- `SdkRealtimeConfig` on `SdkConfig.realtime`, and a new `MyItemsRefreshed` threads event for silent list refreshes.

### Changed
- An open thread now refreshes on live events. The `threadPollingInterval` polling only runs while the live socket is disconnected or disabled.
- Blocs created internally by `openContainer` / `openThreadDetail` are closed when their route is popped.

### Removed
- `FeedbackOSOptions.baseUrl`. The SDK always connects to the FeedbackOS API (the field had no effect in 0.1.1).

### Fixed
- README snippets now match the actual API (`showFeedback(initialType:)`, `FeedbackSubmitStatus`, `getUnreadCount()` returning an `int`, and the `open*` screen helpers).

## [0.1.1] - 2026-11-08

### Added
- **Unified Feedback Container (`FeedbackContainerView`)**:
  - Consolidated community board, roadmap, and user threads into a unified 3-tab segmented interface (`Board` | `Roadmap` | `My requests`).
  - Added persistent '+ New request' floating action button to submit feedback from any tab.
  - Updated facade methods `openBoard()`, `openRoadmap()`, and `openFeedbackDashboard()` to route directly into the container at the appropriate tab, eliminating repetitive route stacking.
- **Modern Design & Theming**:
  - Centralized typography and styling in `AppStyles` (`lib/core/theme/styles.dart`).
  - Added cohesive status color system across dots, badges, and steppers (`Open: #8A8F98`, `Planned: #4DA7FC`, `In progress: #F1CA4B`, `Shipped: #26A644`, `Closed: #62666D`).
  - Refined default dark mode styling and theme tokens for cards, surfaces, and accents.
- **Screenshot Attachments & Smart Compression**:
  - Added screenshot attachment support in feedback form with thumbnail previews and removal (up to 3 images).
  - Implemented client-side compression that strictly guarantees file size under 256 KB while preserving native image resolution.
  - Integrated presigned upload pipeline to obtain upload reference IDs prior to submitting feedback.
- **Real-Time Thread Polling & Discussion Timeline**:
  - Modernized `ThreadDetailView` with chat bubble timeline and 4-step progress stepper (`Open` -> `Planned` -> `In progress` -> `Shipped`).
  - Added lifecycle-aware short polling for active thread discussions (default 4 seconds, configurable via `threadPollingInterval`), pausing when backgrounded and resuming when foregrounded.
  - Added pull-to-refresh (`RefreshIndicator`) on `MyFeedbackListView`.
  - Added optimistic local unread badge clearing when opening feedback threads.

### Changed
- **Modal Feedback Form**:
  - `showFeedback` now opens as a modern modal bottom sheet (`FeedbackFormSheet`) with feedback type selection (`Report bug` / `Idea or request`) and a dedicated confirmation screen ("Thanks, we got it").
  - Added `PopScope` and tap-to-dismiss behavior for smooth keyboard dismissal.
- **Ownership Verification on Taps**:
  - Restricted thread detail screen navigation in Board and Roadmap views strictly to items owned by the current user (`item.isMine`).
- **Configuration & Facade Cleanup**:
  - Simplified `FeedbackOSOptions` with `const` constructor, removing redundant environment URL boilerplate.
  - Streamlined `FeedbackOS.instance` surface, keeping public APIs focused on headless functions and direct UI invocations.

### Fixed
- Fixed bug where "New reply" badge persisted on `MyFeedbackListView` after viewing the thread.
- Fixed repetitive route stacking loops between `RoadmapView` and `BoardView`.
- Fixed null exception on status color getters when resolving colors from stale theme instances.

## [0.1.0] - 2026-10-14

### Added
- **Core SDK Infrastructure**:
  - `FeedbackOS.instance` facade with thread-safe lifecycle and configuration caching.
  - Secure persistent device UUIDv4 generation via `flutter_secure_storage` with in-memory test fallbacks.
  - Device and app metadata collection (`device_info_plus`, `package_info_plus`).
  - Standardized error envelope handling (`invalid_request`, `unauthorized`, `rate_limited`, `upload_not_found`, etc.).
- **Feedback & Identity**:
  - Developer-triggered dialog form (`showFeedback`) supporting bug reports and feature requests.
  - Programmatic submission API (`submitFeedback`) returning typed statuses (`sent`, `queued`, `failed`).
  - Identity management (`identify`, `clearIdentity`) with queue snapshot serialization.
- **Durable Offline Queue**:
  - SQLite persistent queue (`sqflite`) persisting submissions before network delivery.
  - Exponential backoff with jitter and `Retry-After` header respect.
  - Mutex-protected serialized sync triggers on app lifecycle resume and connectivity restoration.
- **Screenshots & Attachments**:
  - Presigned direct-to-storage upload pipeline (`POST /v1/sdk/uploads` reservation -> direct `PUT` to R2).
  - Strict client-side validation against MIME types and config size limits.
  - Expired upload renewal during offline queue replay.
- **Community Board & Product Roadmap**:
  - Typed endpoints for `GET /v1/sdk/board`, `POST /v1/sdk/items/{id}/vote`, and `DELETE /v1/sdk/items/{id}/vote`.
  - `BoardView` and `RoadmapView` presentation widgets with BLoC state management (`BoardBloc`).
  - `GET /v1/sdk/roadmap` categorized by Planned, In Progress, and Shipped.
- **Feedback Threads & Discussions**:
  - Typed endpoints for `GET /v1/sdk/me/unread`, `GET /v1/sdk/me/items`, `GET /v1/sdk/me/items/{id}`, `POST /v1/sdk/me/items/{id}/replies`, and `POST /v1/sdk/me/items/{id}/read`.
  - `MyFeedbackListView` and `ThreadDetailView` presentation widgets with `ThreadsBloc`.
- **Example App**:
  - Comprehensive Flutter example application built with `go_router` and BLoC demonstrating full feature set.
