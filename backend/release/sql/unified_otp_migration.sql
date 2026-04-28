-- ============================================================================
-- STARDUST VAULT — UNIFIED OTP MIGRATION
-- Run this in MySQL (RDS via Termius)
-- Date: 2026-04-27
-- Purpose: Add 'UNIFIED' to otp_codes.channel enum to support simultaneous 
--          Phone + Email verification.
-- ============================================================================

-- STEP 1: Update otp_codes channel enum
-- This adds 'UNIFIED' to the existing list: 'EMAIL','WHATSAPP','SMS'
ALTER TABLE `otp_codes` MODIFY COLUMN `channel` ENUM('EMAIL','WHATSAPP','SMS','UNIFIED') NOT NULL;

-- STEP 2: Optional Cleanup (Ensure no orphans)
-- This ensures any existing 'UNIFIED' inserts that might have defaulted 
-- to an empty string (if not in strict mode) are handled, 
-- though it's safer to just let users re-request a new OTP.

COMMIT;
