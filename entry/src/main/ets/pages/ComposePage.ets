import { ArcList, ArcListItem } from '@kit.ArkUI';
import cryptoService from '../util/CryptoService';
import { StorageService } from '../util/StorageService';
import { NoteEntry } from '../model/NoteEntry';
import { buffer } from '@kit.ArkTS';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';

@Builder
export function ComposePageBuilder() {
  ComposePage();
}

@Component
struct ComposePage {
  @State pathStack: NavPathStack = new NavPathStack();
  @State note: string = '';
  @State statusCode: number = 0;
  @State saved: boolean = false;
  @State savedNotes: NoteEntry[] = [];

  /**
   * Returns current local time in HH:mm format for note metadata.
   */
  getTimestamp(): string {
    let now = new Date();
    let h = now.getHours().toString().padStart(2, '0');
    let m = now.getMinutes().toString().padStart(2, '0');
    return `${h}:${m}`;
  }

  /**
   * Validates, encrypts, and stores the current note.
   */
  handleSave(): void {
    if (this.saved) {
      return;
    }
    if (!this.note.trim()) {
      this.statusCode = 1;
      return;
    }

    try {
      let encKey = StorageService.getEncKey();
      let hmacKey = StorageService.getHmacKey();
      let iv = cryptoService.genIvParamsSpec();
      let plainText: cryptoFramework.DataBlob = {
        data: new Uint8Array(buffer.from(this.note.trim(), 'utf-8').buffer)
      };
      let encrypted = cryptoService.encryptMessage(encKey, plainText, iv);
      let hash = cryptoService.hashData(encrypted.data);
      let hmac = cryptoService.computeHmac(hmacKey, encrypted.data);

      StorageService.addNote(this.note.trim().substring(0, 18), encrypted, iv, hash, hmac, this.getTimestamp());
      this.saved = true;
      this.savedNotes = StorageService.getNotes().slice();
    } catch (e) {
      this.statusCode = 2;
    }
  }

  /**
   * Builds compose and post-save views in one navigation destination.
   */
  build() {
    NavDestination() {
      if (!this.saved) {
        Column({ space: 10 }) {
          Row({ space: 8 }) {
            Button($r('app.string.back_symbol'))
              .width(28).height(28).fontSize(18).borderRadius(14)
              .backgroundColor($r('app.color.surface_secondary'))
              .fontColor($r('app.color.text_primary'))
              .padding(0)
              .onClick(() => this.pathStack.pop())
            Text($r('app.string.new_note'))
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
          }
          .width('68%').justifyContent(FlexAlign.Start)

          TextInput({ placeholder: $r('app.string.compose_placeholder') })
            .width('68%').height(44)
            .backgroundColor($r('app.color.surface_primary'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(12)
            .borderRadius(10)
            .placeholderFont({ size: 11 })
            .placeholderColor($r('app.color.text_muted'))
            .onChange((v: string) => {
              this.note = v;
              this.statusCode = 0;
            })

          Button($r('app.string.encrypt_and_save'))
            .width('68%').height(34).fontSize(12).borderRadius(17)
            .backgroundColor($r('app.color.button_primary'))
            .fontColor(Color.White)
            .onClick(() => this.handleSave())

          if (this.statusCode !== 0) {
            Text(this.statusCode === 1 ? $r('app.string.note_empty_error') : $r('app.string.encryption_failed_error'))
              .fontSize(10)
              .fontColor($r('app.color.accent_danger'))
              .textAlign(TextAlign.Center)
          }
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .width('100%').height('100%')
        .backgroundColor($r('app.color.app_bg'))
      } else {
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
                Text($r('app.string.saved_title'))
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.accent_success'))
              }
              .height(44)
              .padding({ left: 16 })
            }

            ForEach(this.savedNotes, (note: NoteEntry) => {
              ArcListItem() {
                Column({ space: 3 }) {
                  Text(note.preview + (note.preview.length >= 18 ? '...' : ''))
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                  Row({ space: 6 }) {
                    Text(note.timestamp).fontSize(9).fontColor($r('app.color.text_secondary'))
                    Text(`#${note.hash.substring(0, 6)}`).fontSize(9).fontColor($r('app.color.accent_info'))
                    Text($r('app.string.hmac_ok')).fontSize(9).fontColor($r('app.color.accent_success'))
                  }
                }
                .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              }
            }, (note: NoteEntry) => note.id.toString())
          }
        }
        .width('100%').height('100%')
        .backgroundColor($r('app.color.app_bg'))
      }
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.app_bg'))
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}

