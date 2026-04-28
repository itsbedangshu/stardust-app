# Task Plan: Stardust Vault Finalization
**Goal:** Achieve 100% feature parity with production screenshots and finalize governance flows.

## Status Overview
| Phase | Task | Status | Note |
|-------|------|--------|------|
| 1 | Account Dossier Refactor | ✅ Complete | Added score, email verification, pickers. |
| 2 | Vault Access Flow Sync | ✅ Complete | Backend logic matches release folder requirements. |
| 3 | Dashboard Health Integration | ✅ Complete | Navigation and keywords fixed. |
| 4 | Manual Verification & Testing | ⏳ Pending | Needs backend deployment to AWS. |
| 5 | Remaining Screenshot Parity | ⏳ Pending | 10+ screens remaining. |

## Completed Phases

### Phase 1: Account Dossier
- [x] Refactor `AccountScreen` into sections.
- [x] Implement Email OTP verification flow.
- [x] Add Dossier Completeness progress bar.
- [x] Add Gender/DOB selection modals.

### Phase 2: Vault Access Flow
- [x] Ensure Phone + Security Code verification flow.
- [x] Update `verifyLinkOTP` to set `is_verified`.
- [x] Return `is_linked` in `getInheritedAccounts`.
- [x] Enable dropdown access for verified vaults.

## Future Phases

### Phase 3: Parity & Polish
- [ ] Align `NomineeForm` with screenshots (colors/spacing).
- [ ] Align `AssetCategories` with screenshots.
- [ ] Implement remaining 10+ screens from docx.

### Phase 4: Production Readiness
- [ ] Run `build-app-release.sh` and deploy to EC2.
- [ ] End-to-end test of the Legacy Protection Protocol (Inactivity -> Pulse -> Access).
