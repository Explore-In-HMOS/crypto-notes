import { StorageService } from '../util/StorageService';

@Entry
@Component
struct Index {
  @State navPathStack: NavPathStack = new NavPathStack();
  // Reactively updated by StorageService via AppStorage.
  @StorageLink('noteCount') noteCount: number = 0;
  @State sessionReady: boolean = false;

  /**
   * Initializes session keys before enabling navigation actions.
   */
  aboutToAppear() {
    try {
      StorageService.getEncKey();
      StorageService.getHmacKey();
      this.sessionReady = true;
    } catch (e) {
      this.sessionReady = false;
    }
  }

  /**
   * Renders the landing page and routes to compose and journal pages.
   */
  build() {
    Navigation(this.navPathStack) {
      Column({ space: 10 }) {
        Text($r('app.string.app_title'))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Row({ space: 5 }) {
          Circle({ width: 6, height: 6 })
            .fill(this.sessionReady ? $r('app.color.accent_success') : $r('app.color.accent_danger'))
          Text(this.sessionReady ? $r('app.string.session_active') : $r('app.string.session_init_failed'))
            .fontSize(10)
            .fontColor(this.sessionReady ? $r('app.color.accent_success') : $r('app.color.accent_danger'))
        }
        .padding({ left: 10, right: 10, top: 3, bottom: 3 })
        .backgroundColor($r('app.color.surface_primary'))
        .borderRadius(10)

        Button({ type: ButtonType.Normal }) {
          Row({ space: 6 }) {
            Text($r('app.string.add_symbol')).fontSize(15).fontColor(Color.White).fontWeight(FontWeight.Bold)
            Text($r('app.string.new_note')).fontSize(13).fontColor(Color.White)
          }
        }
        .width('72%').height(38).borderRadius(19).backgroundColor($r('app.color.button_success'))
        .onClick(() => this.navPathStack.pushPathByName('ComposePage', null))

        Button({ type: ButtonType.Normal }) {
          Row({ space: 6 }) {
            Text($r('app.string.journal')).fontSize(13).fontColor(Color.White)
            Text(`(${this.noteCount})`).fontSize(11).fontColor($r('app.color.text_secondary'))
          }
        }
        .width('72%').height(38).borderRadius(19).backgroundColor($r('app.color.button_primary'))
        .onClick(() => this.navPathStack.pushPathByName('JournalPage', null))
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .width('100%')
      .height('100%')
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .backgroundColor($r('app.color.app_bg'))
  }
}

