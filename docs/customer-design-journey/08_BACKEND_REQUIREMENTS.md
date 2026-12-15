# Backend and device requirements

The milestone begins with static local data and local interactions while preserving live sign-in/auth/session behavior. The following are seams and questions, not API contracts. No production endpoint, response format, SLA or behavior should be invented.

## Local UI now vs later operation

| Capability | Static-first local behavior | Future backend/device work |
|---|---|---|
| Garment/style/colors/material/detail/fit | Local catalog option IDs; controller updates draft; board reflects values. | Catalog availability, designer compatibility, price/lead-time impacts and server validation. |
| Designer selection | Local mock list and existing profile data. | Search/availability, quote, designer profile freshness and assignment rules. |
| Saved/guided measurements | Local sample profile (Figma example chest 88, waist 70, shoulder 39, sleeve 58, hips 96, height 168 cm) and in-memory guided input. | User-owned profile CRUD, units/ranges, versioning, consent/access by designer, garment-specific field requirements. |
| Image reference | Local mock image metadata or platform picker result. | Upload, storage IDs/URLs, size/type limits, virus/content handling, retention/deletion and designer visibility. |
| Occasion/reference match | Static manually selected suggestions. Clearly label mock where appropriate. | AI/model/service contract, uncertainty, explainability, user override, image data processing consent and latency/failure. |
| Written idea/final note | Local text input and draft state. | Text validation/limits, storage/access/deletion. |
| Voice idea | Device capture/playback with permission if implemented; otherwise local nonfunctional placeholder must not imply upload/transcription. | Audio upload, transcription/AI provider, language selection (Arabic/English), retention and consent. |
| Date and EGP budget | Local calendar/value input, currency label EGP. | Date timezone/cutoff rules; min/max/currency and whether budget is target, estimate or hard ceiling. |
| Save/resume | In-memory or explicitly approved local persistence; ownership-bound. | Cross-device sync, optimistic concurrency/version conflicts, account logout/deletion and retention. |
| Submit | Local mock confirmation only; do not claim a request reached Laila. | Endpoint, request DTO, ownership/authorization, idempotency key, duplicate policy, validation errors, network timeout/status reconciliation. |
| Sent/Track | Mock local presentation with clear demo boundary. | Durable request ID, status lifecycle, tracking events, polling/push notifications, cancellation/resubmission policy. |

## Data contract questions for product/backend

1. What are stable IDs, labels, compatibility rules and lifecycle for garment, style, color, fabric feel/material, details and extras?
2. Which values can be `designer decides`, `not applicable`, omitted or explicit `none`; how are they serialized?
3. Confirm required measurements for each garment. Journey rows indicate blazer: Chest/Waist/Shoulder/Arm; dress: those four plus Hips/Height. The shared Chest step itself says “MEASUREMENT 1 / 6”, which conflicts with the four-step blazer route unless it changes conditionally. Confirm this Figma inconsistency, units (SavedFit says centimeters), accepted precision/ranges, requiredness, validation source and whether backend requires every field to submit.
4. Define global sizes XS–XXL per garment/designer and how a saved measurement profile maps to those sizes. Decide snapshot vs current profile reference.
5. For partial measurements and “finish later”, may an incomplete request be submitted, or must it remain draft until complete? Who may edit measurement profiles?
6. What format, limits and timezone rules govern dates? What does “Flexible” mean?
7. What is budget unit precision, min/max, negotiability and display/serialization contract for EGP?
8. Define image formats, maximum count/size, upload protocol, attachment ownership, removal, thumbnail/cache behavior and retention.
9. Define voice duration/codec, whether app stores audio or transcript, Arabic/English language treatment and consent/retention.
10. Define designer assignment/change policy, availability recheck, quote/pricing and how change of designer impacts an already submitted draft.
11. Define submission idempotency, retry/status check, request IDs, lifecycle statuses, notification and tracking APIs.
12. Confirm draft policy on logout, account deletion, expired session and shared devices. Requirement: no cross-account data leakage.

## Security/operational boundaries

- Continue using the established `AuthSessionStore` and authenticated user identity. Do not persist auth tokens in design draft payloads.
- Keep design draft API calls behind an injected repository/service; mock repository must be visibly local and swappable.
- Do not upload customer photos/audio before user action and future consented service contract.
- On sign-out or a new user, close old in-memory state and prove owner match before resume. Server must authorize every draft by account identity.
- Treat submit timeout as unknown outcome and query/reconcile with idempotency key before offering retry.
