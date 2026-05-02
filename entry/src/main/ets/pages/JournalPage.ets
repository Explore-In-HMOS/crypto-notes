import { ArcList, ArcListItem } from '@kit.ArkUI';
import cryptoService from '../util/CryptoService';
import { StorageService } from '../util/StorageService';
import { NoteEntry } from '../model/NoteEntry';
import { buffer } from '@kit.ArkTS';

@Builder
export function JournalPageBuilder() {
  JournalPage();
}

@Component
struct JournalPage {
  @State pathStack: NavPathStack = new NavPathStack();
  @State notes: NoteEntry[] = [];
  @State expandedId: number = -1;
  @State decryptedText: string = '';
  @State integrityOk: boolean = false;
  @State decryptFailed: boolean = false;

  /**
   * Loads the current in-memory note list when the page becomes visible.
   */
  aboutToAppear() {
    this.notes = StorageService.getNotes().slice();
  }

  /**
   * Expands or collapses one note, decrypting and validating integrity on demand.
   */
  handleTap(note: NoteEntry): void {
    if (this.expandedId === note.id) {
      this.expandedId = -1;
      this.decryptedText = '';
      this.decryptFailed = false;
      return;
    }

    try {
      let encKey = StorageService.getEncKey();
      let hmacKey = StorageService.getHmacKey();
      this.integrityOk = cryptoService.verifyHmac(hmacKey, note.encryptedData.data, note.hmac);
      let decrypted = cryptoService.decryptMessage(encKey, note.encryptedData, note.iv);
      this.decryptedText = buffer.from(decrypted.data).toString('utf-8');
      this.decryptFailed = false;
      this.expandedId = note.id;
    } catch (e) {
      this.decryptedText = '';
      this.decryptFailed = true;
      this.integrityOk = false;
      this.expandedId = note.id;
    }
  }

  /**
   * Deletes one note and resets expanded state if that note was selected.
   */
  handleDelete(noteId: number): void {
    StorageService.deleteNote(noteId);
    this.notes = StorageService.getNotes().slice();
    if (this.expandedId === noteId) {
      this.expandedId = -1;
      this.decryptedText = '';
      this.decryptFailed = false;
    }
  }

  /**
   * Builds the journal list with expandable decrypted content and integrity state.
   */
  build() {
    NavDestination() {
      Stack() {
        ArcList({ initialIndex: 0 }) {
          ArcListItem() {
            Row({ space: 8 }) {
              Button($r('app.string.back_symbol'))
                .width(26).height(26).fontSize(17).borderRadius(13)
                .backgroundColor($r('app.color.surface_secondary'))
                .fontColor($r('app.color.text_primary'))
                .padding(0)
                .onClick(() => this.pathStack.pop())
              Text($r('app.string.journal'))
                .fontSize(14).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
              Text(`(${this.notes.length.toString()})`)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
            }
            .height(44)
            .padding({ left: 16 })
          }

          if (this.notes.length === 0) {
            ArcListItem() {
              Column({ space: 6 }) {
                Text($r('app.string.no_notes')).fontSize(13).fontColor($r('app.color.text_secondary'))
                Text($r('app.string.no_notes_hint')).fontSize(10).fontColor($r('app.color.text_muted'))
              }
              .width('100%').height(160)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
          }

          ForEach(this.notes, (note: NoteEntry) => {
            ArcListItem() {
              Column({ space: 6 }) {
                Row({ space: 6 }) {
                  Column({ space: 2 }) {
                    Text(note.preview + (note.preview.length >= 18 ? '...' : ''))
                      .fontSize(12).fontColor($r('app.color.text_primary')).maxLines(1)
                    Row({ space: 5 }) {
                      Text(note.timestamp).fontSize(9).fontColor($r('app.color.text_secondary'))
                      Text(`#${note.hash.substring(0, 6)}`).fontSize(9).fontColor($r('app.color.accent_info'))
                    }
                  }
                  .layoutWeight(1).alignItems(HorizontalAlign.Start)

                  Button($r('app.string.delete_symbol'))
                    .width(24).height(24).fontSize(13).borderRadius(12)
                    .backgroundColor($r('app.color.surface_secondary'))
                    .fontColor($r('app.color.accent_danger'))
                    .padding(0)
                    .onClick(() => this.handleDelete(note.id))
                }
                .width('100%')

                if (this.expandedId === note.id) {
                  Column({ space: 4 }) {
                    Text(this.decryptFailed ? $r('app.string.decryption_failed_error') : this.decryptedText)
                      .fontSize(11)
                      .fontColor($r('app.color.text_primary'))
                      .maxLines(4)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .width('100%')
                    Row({ space: 4 }) {
                      Circle({ width: 6, height: 6 })
                        .fill(this.integrityOk ? $r('app.color.accent_success') : $r('app.color.accent_warning'))
                      Text(this.integrityOk ? $r('app.string.hmac_intact') : $r('app.string.hmac_mismatch'))
                        .fontSize(9)
                        .fontColor(this.integrityOk ? $r('app.color.accent_success') : $r('app.color.accent_warning'))
                    }
                  }
                  .width('100%')
                  .padding({ left: 6, right: 6, top: 6, bottom: 4 })
                  .backgroundColor($r('app.color.app_bg'))
                  .borderRadius(8)
                }
              }
              .width('100%')
              .padding({ left: 16, right: 12, top: 10, bottom: 10 })
              .onClick(() => this.handleTap(note))
            }
          }, (note: NoteEntry) => note.id.toString())
        }
      }
      .width('100%').height('100%')
      .backgroundColor($r('app.color.app_bg'))
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.app_bg'))
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}

