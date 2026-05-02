import { cryptoFramework } from '@kit.CryptoArchitectureKit';

/**
 * Data model for one encrypted journal note.
 */
export class NoteEntry {
  id: number;
  preview: string;
  encryptedData: cryptoFramework.DataBlob;
  iv: cryptoFramework.IvParamsSpec;
  hash: string; // SHA-256 hex digest of encrypted bytes.
  hmac: string; // HMAC-SHA256 hex digest of encrypted bytes.
  timestamp: string;

  /**
   * Creates a note entry snapshot used by compose and journal pages.
   */
  constructor(
    id: number,
    preview: string,
    encryptedData: cryptoFramework.DataBlob,
    iv: cryptoFramework.IvParamsSpec,
    hash: string,
    hmac: string,
    timestamp: string
  ) {
    this.id = id;
    this.preview = preview;
    this.encryptedData = encryptedData;
    this.iv = iv;
    this.hash = hash;
    this.hmac = hmac;
    this.timestamp = timestamp;
  }
}
