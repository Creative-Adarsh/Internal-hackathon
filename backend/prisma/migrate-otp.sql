-- Email-based OTP support for otp_codes
ALTER TABLE otp_codes ADD COLUMN IF NOT EXISTS email text;
ALTER TABLE otp_codes ALTER COLUMN phone DROP NOT NULL;
CREATE INDEX IF NOT EXISTS idx_otp_email ON otp_codes (email);
