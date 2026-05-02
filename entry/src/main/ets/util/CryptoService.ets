import { cryptoFramework } from '@kit.CryptoArchitectureKit';

/**
 * Converts byte data into a lowercase hex string.
 */
function toHex(data: Uint8Array): string {
  let result: string = '';
  for (let i = 0; i < data.length; i++) {
    result += data[i].toString(16).padStart(2, '0');
  }
  return result;
}

/**
 * Cryptographic helpers for random generation, AES encryption, and integrity checks.
 */
export default class CryptoService {
  /**
   * Generates secure random bytes.
   */
  static generateRandom(len: number): cryptoFramework.DataBlob {
    let rand = cryptoFramework.createRandom();
    return rand.generateRandomSync(len);
  }

  /**
   * Creates a 16-byte IV parameter object for AES-CBC.
   */
  static genIvParamsSpec(): cryptoFramework.IvParamsSpec {
    let ivBlob = CryptoService.generateRandom(16);
    let ivParamsSpec: cryptoFramework.IvParamsSpec = {
      algName: 'IvParamsSpec',
      iv: ivBlob
    };
    return ivParamsSpec;
  }

  /**
   * Encrypts plaintext with AES128|CBC|PKCS7 and a caller-provided IV.
   */
  static encryptMessage(
    symKey: cryptoFramework.SymKey,
    plainText: cryptoFramework.DataBlob,
    iv: cryptoFramework.IvParamsSpec
  ): cryptoFramework.DataBlob {
    let cipher = cryptoFramework.createCipher('AES128|CBC|PKCS7');
    cipher.initSync(cryptoFramework.CryptoMode.ENCRYPT_MODE, symKey, iv);
    return cipher.doFinalSync(plainText);
  }

  /**
   * Decrypts ciphertext with AES128|CBC|PKCS7 and the stored IV.
   */
  static decryptMessage(
    symKey: cryptoFramework.SymKey,
    cipherText: cryptoFramework.DataBlob,
    iv: cryptoFramework.IvParamsSpec
  ): cryptoFramework.DataBlob {
    let decoder = cryptoFramework.createCipher('AES128|CBC|PKCS7');
    decoder.initSync(cryptoFramework.CryptoMode.DECRYPT_MODE, symKey, iv);
    return decoder.doFinalSync(cipherText);
  }

  /**
   * Converts raw bytes into an AES-128 symmetric key object.
   */
  static genSymKeyByData(symKeyData: Uint8Array): cryptoFramework.SymKey {
    let symKeyBlob: cryptoFramework.DataBlob = { data: symKeyData };
    let aesGenerator = cryptoFramework.createSymKeyGenerator('AES128');
    return aesGenerator.convertKeySync(symKeyBlob);
  }

  /**
   * Computes a SHA-256 digest and returns a 64-character hex string.
   */
  static hashData(data: Uint8Array): string {
    let md = cryptoFramework.createMd('SHA256');
    md.updateSync({ data: data });
    let digest = md.digestSync();
    return toHex(digest.data);
  }

  /**
   * Computes an HMAC-SHA256 signature and returns a 64-character hex string.
   */
  static computeHmac(hmacKey: cryptoFramework.SymKey, data: Uint8Array): string {
    let mac = cryptoFramework.createMac('SHA256');
    mac.initSync(hmacKey);
    mac.updateSync({ data: data });
    let result = mac.doFinalSync();
    return toHex(result.data);
  }

  /**
   * Verifies HMAC integrity by recomputing the expected signature.
   */
  static verifyHmac(hmacKey: cryptoFramework.SymKey, data: Uint8Array, expectedHmac: string): boolean {
    try {
      let computed = CryptoService.computeHmac(hmacKey, data);
      return computed === expectedHmac;
    } catch (e) {
      return false;
    }
  }
}
