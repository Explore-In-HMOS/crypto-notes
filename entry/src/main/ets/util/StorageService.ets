import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { NoteEntry } from '../model/NoteEntry';

/**
 * In-memory storage for session keys and encrypted note entries.
 */
export class StorageService {
  static notes: NoteEntry[] = [];
  static nextId: number = 1;
  static encKey: cryptoFramework.SymKey | null = null;
  static hmacKey: cryptoFramework.SymKey | null = null;

  /**
   * Returns the AES-128 key, generating it once per app session.
   */
  static getEncKey(): cryptoFramework.SymKey {
    if (StorageService.encKey === null) {
      let gen = cryptoFramework.createSymKeyGenerator('AES128');
      StorageService.encKey = gen.generateSymKeySync();
    }
    return StorageService.encKey as cryptoFramework.SymKey;
  }

  /**
   * Returns the HMAC-SHA256 key, generating it once per app session.
   */
  static getHmacKey(): cryptoFramework.SymKey {
    if (StorageService.hmacKey === null) {
      let gen = cryptoFramework.createSymKeyGenerator('HMAC|SHA256');
      StorageService.hmacKey = gen.generateSymKeySync();
    }
    return StorageService.hmacKey as cryptoFramework.SymKey;
  }

  /**
   * Creates a note entry and inserts it at the beginning of the list.
   */
  static addNote(
    preview: string,
    encryptedData: cryptoFramework.DataBlob,
    iv: cryptoFramework.IvParamsSpec,
    hash: string,
    hmac: string,
    timestamp: string
  ): NoteEntry {
    let entry = new NoteEntry(
      StorageService.nextId++,
      preview,
      encryptedData,
      iv,
      hash,
      hmac,
      timestamp
    );
    StorageService.notes.unshift(entry);
    AppStorage.setOrCreate<number>('noteCount', StorageService.notes.length);
    return entry;
  }

  /**
   * Returns all notes currently stored in memory.
   */
  static getNotes(): NoteEntry[] {
    return StorageService.notes;
  }

  /**
   * Returns one note by id or null when not found.
   */
  static getNote(id: number): NoteEntry | null {
    for (let i = 0; i < StorageService.notes.length; i++) {
      if (StorageService.notes[i].id === id) {
        return StorageService.notes[i];
      }
    }
    return null;
  }

  /**
   * Deletes one note by id and synchronizes the note counter.
   */
  static deleteNote(id: number): void {
    let idx: number = -1;
    for (let i = 0; i < StorageService.notes.length; i++) {
      if (StorageService.notes[i].id === id) {
        idx = i;
        break;
      }
    }
    if (idx >= 0) {
      StorageService.notes.splice(idx, 1);
      AppStorage.setOrCreate<number>('noteCount', StorageService.notes.length);
    }
  }

  /**
   * Convenience getter for the current note count.
   */
  static get count(): number {
    return StorageService.notes.length;
  }
}
