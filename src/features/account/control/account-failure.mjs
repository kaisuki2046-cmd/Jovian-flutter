export class AccountError extends Error {
  constructor(status, code) {
    super('Account request failed');
    this.status = status;
    this.code = code;
  }
}

export function fail(status, code) {
  throw new AccountError(status, code);
}
