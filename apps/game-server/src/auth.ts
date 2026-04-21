/**
 * JWT verification. In production this would verify the Clerk-issued token
 * using the public JWKS. For now this is a minimal placeholder that accepts
 * unsigned base64url-encoded JSON with `{ sub, name }`. A real verifier can
 * be dropped in later without changing the server surface.
 */
export interface TokenClaims {
  sub: string;
  name?: string;
}

export async function verifyToken(token: string): Promise<TokenClaims> {
  const parts = token.split('.');
  if (parts.length !== 3) throw new Error('not a JWT');
  const payloadB64 = parts[1];
  if (!payloadB64) throw new Error('empty payload');
  const padded = payloadB64.replace(/-/g, '+').replace(/_/g, '/');
  const decoded = Buffer.from(padded, 'base64').toString('utf8');
  const obj = JSON.parse(decoded) as TokenClaims;
  if (!obj.sub) throw new Error('missing sub');
  return obj;
}
