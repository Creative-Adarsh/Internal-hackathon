import { Injectable, Logger } from '@nestjs/common';
import * as nodemailer from 'nodemailer';

@Injectable()
export class MailService {
  private readonly logger = new Logger('MailService');
  private transporter: nodemailer.Transporter | null = null;

  constructor() {
    const host = process.env.SMTP_HOST;
    const user = process.env.SMTP_USER;
    const pass = process.env.SMTP_PASS;

    if (host && user && pass) {
      const port = Number(process.env.SMTP_PORT ?? 587);
      this.transporter = nodemailer.createTransport({
        host,
        port,
        secure: port === 465, // 465 = SSL, 587 = STARTTLS
        auth: { user, pass },
      });
      this.logger.log(`SMTP configured (${host}:${port})`);
    } else {
      this.logger.warn(
        'SMTP not configured — OTP emails will be logged to console only (dev mode).',
      );
    }
  }

  /** True when real emails can be sent. */
  get enabled(): boolean {
    return this.transporter !== null;
  }

  async sendOtp(to: string, code: string): Promise<void> {
    const from = process.env.SMTP_FROM || process.env.SMTP_USER || 'no-reply@kumbhconnect.app';
    const subject = 'Your Kumbh Connect verification code';
    const text = `Your verification code is ${code}. It expires in 5 minutes.`;
    const html = `
      <div style="font-family:Arial,sans-serif;max-width:420px;margin:auto">
        <h2 style="color:#e07b39">Kumbh Connect</h2>
        <p>Your verification code is:</p>
        <p style="font-size:32px;font-weight:bold;letter-spacing:6px">${code}</p>
        <p style="color:#777">This code expires in 5 minutes. If you didn't request it, ignore this email.</p>
      </div>`;

    if (!this.transporter) {
      this.logger.log(`[DEV EMAIL] to=${to} code=${code}`);
      return;
    }

    try {
      await this.transporter.sendMail({ from, to, subject, text, html });
      this.logger.log(`OTP email sent to ${to}`);
    } catch (err) {
      this.logger.error(`Failed to send OTP email to ${to}: ${err.message ?? err}`);
      // Still log the code so the dev can test manually
      this.logger.log(`[FALLBACK] to=${to} code=${code}`);
    }
  }
}
