import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { importPKCS8, SignJWT } from 'jose';
import { Env } from '../config/env.js';

export const STORE_OFF = 'A compra de Pérolas ainda não está disponível.';
export const STORE_DOWN =
  'Não deu para falar com a Google Play. Tente de novo daqui a pouco.';

const API = 'https://androidpublisher.googleapis.com/androidpublisher/v3';
const SCOPE = 'https://www.googleapis.com/auth/androidpublisher';
const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const TOKEN_MARGIN_MS = 60_000;

/** A compra como a Google Play a guarda (purchases.products.get). */
export interface ProductPurchase {
  orderId: string;
  /** 0 paga, 1 cancelada, 2 pendente. */
  purchaseState: number;
  /** 0 ainda não consumida, 1 consumida. */
  consumptionState: number;
  quantity: number;
}

export interface VoidedPurchase {
  orderId: string;
}

/**
 * A conversa com a Google Play Developer API (premium-currency/04). Os testes
 * trocam esta classe por uma falsa.
 */
export abstract class GooglePlayApi {
  abstract readonly configured: boolean;
  /** Nulo se o Google não conhece o token para esse produto. */
  abstract getPurchase(
    productId: string,
    token: string,
  ): Promise<ProductPurchase | null>;
  abstract consume(productId: string, token: string): Promise<void>;
  abstract voidedPurchases(sinceMs: number): Promise<VoidedPurchase[]>;
}

interface ServiceAccount {
  client_email: string;
  private_key: string;
}

@Injectable()
export class GooglePlayHttpApi extends GooglePlayApi {
  readonly configured: boolean;
  private readonly packageName: string;
  private readonly account: ServiceAccount | null;
  private accessToken = '';
  private accessTokenUntil = 0;

  constructor(config: ConfigService<Env, true>) {
    super();
    this.packageName =
      config.get('GOOGLE_PLAY_PACKAGE_NAME', { infer: true }) ?? '';
    this.account = parseServiceAccount(
      config.get('GOOGLE_PLAY_SERVICE_ACCOUNT', { infer: true }) ?? '',
    );
    this.configured = this.packageName !== '' && this.account !== null;
  }

  async getPurchase(
    productId: string,
    token: string,
  ): Promise<ProductPurchase | null> {
    const response = await this.call(
      'GET',
      `${this.productPath(productId, token)}`,
    );
    // O Google responde 400 ou 404 para um token que não é desse produto.
    if (response.status === 400 || response.status === 404) return null;
    const body = (await this.json(response)) as Partial<ProductPurchase>;
    if (typeof body.orderId !== 'string' || body.orderId === '') return null;
    return {
      orderId: body.orderId,
      purchaseState: body.purchaseState ?? 0,
      consumptionState: body.consumptionState ?? 0,
      quantity: body.quantity ?? 1,
    };
  }

  async consume(productId: string, token: string): Promise<void> {
    await this.json(
      await this.call('POST', `${this.productPath(productId, token)}:consume`),
    );
  }

  async voidedPurchases(sinceMs: number): Promise<VoidedPurchase[]> {
    const found: VoidedPurchase[] = [];
    let page = '';
    do {
      const query = new URLSearchParams({
        startTime: String(sinceMs),
        type: '0',
      });
      if (page !== '') query.set('token', page);
      const body = (await this.json(
        await this.call(
          'GET',
          `/applications/${this.packageName}/purchases/voidedpurchases?${query.toString()}`,
        ),
      )) as {
        voidedPurchases?: { orderId?: string }[];
        tokenPagination?: { nextPageToken?: string };
      };
      for (const voided of body.voidedPurchases ?? []) {
        if (voided.orderId) found.push({ orderId: voided.orderId });
      }
      page = body.tokenPagination?.nextPageToken ?? '';
    } while (page !== '');
    return found;
  }

  private productPath(productId: string, token: string): string {
    return (
      `/applications/${this.packageName}/purchases/products/` +
      `${encodeURIComponent(productId)}/tokens/${encodeURIComponent(token)}`
    );
  }

  private async call(method: string, path: string): Promise<Response> {
    if (!this.configured) throw new ServiceUnavailableException(STORE_OFF);
    try {
      return await fetch(API + path, {
        method,
        headers: { Authorization: `Bearer ${await this.token()}` },
      });
    } catch {
      throw new ServiceUnavailableException(STORE_DOWN);
    }
  }

  private async json(response: Response): Promise<unknown> {
    if (!response.ok) throw new ServiceUnavailableException(STORE_DOWN);
    const text = await response.text();
    return text === '' ? {} : (JSON.parse(text) as unknown);
  }

  /** O token de acesso da conta de serviço, guardado até perto de vencer. */
  private async token(): Promise<string> {
    if (Date.now() < this.accessTokenUntil) return this.accessToken;
    const account = this.account!;
    const assertion = await new SignJWT({ scope: SCOPE })
      .setProtectedHeader({ alg: 'RS256', typ: 'JWT' })
      .setIssuer(account.client_email)
      .setAudience(TOKEN_URL)
      .setIssuedAt()
      .setExpirationTime('1h')
      .sign(await importPKCS8(account.private_key, 'RS256'));
    const response = await fetch(TOKEN_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion,
      }),
    });
    if (!response.ok) throw new ServiceUnavailableException(STORE_DOWN);
    const body = (await response.json()) as {
      access_token: string;
      expires_in: number;
    };
    this.accessToken = body.access_token;
    this.accessTokenUntil =
      Date.now() + body.expires_in * 1000 - TOKEN_MARGIN_MS;
    return this.accessToken;
  }
}

/** O JSON da chave, puro ou em base64 (mais fácil de colar no Render). */
export function parseServiceAccount(raw: string): ServiceAccount | null {
  const text = raw.trim();
  if (text === '') return null;
  try {
    const json = text.startsWith('{')
      ? text
      : Buffer.from(text, 'base64').toString('utf8');
    const account = JSON.parse(json) as Partial<ServiceAccount>;
    if (!account.client_email || !account.private_key) return null;
    return {
      client_email: account.client_email,
      private_key: account.private_key,
    };
  } catch {
    return null;
  }
}
