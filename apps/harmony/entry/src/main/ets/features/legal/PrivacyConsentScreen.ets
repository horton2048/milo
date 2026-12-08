import { MILO_COLORS, MILO_RADIUS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloPrimaryButton, MiloBackLink } from '../ui/MiloButtons';
import { MiloPill } from '../ui/MiloChrome';
import { LegalDocumentScreen } from './LegalDocumentScreen';

@Component
export struct PrivacyConsentScreen {
  onAccept: () => void = () => {};
  @Prop errorText: string = '';
  @State document: string = '';
  @State declined: boolean = false;

  @Builder
  point(heading: string, detail: string) {
    Column() {
      Text(heading).fontSize(13).fontColor(MILO_COLORS.inkDim).letterSpacing(1)
      Text(detail).fontSize(14).lineHeight(24).fontColor('rgba(234,230,255,0.78)').margin({ top: 6 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    if (this.document.length > 0) {
      LegalDocumentScreen({ document: this.document, onBack: () => { this.document = ''; } })
    } else {
      Column() {
        Scroll() {
          Column() {
            MoodPlanet({ moodId: 'okay', planetSize: 96 })
            Text('欢迎来到 MILO')
              .fontSize(28).lineHeight(38).fontFamily('serif').fontWeight(FontWeight.Medium)
              .fontColor(MILO_COLORS.ink).margin({ top: 12 })
            Text('请先了解我们如何保护你的记录')
              .fontSize(14).lineHeight(22).fontColor(MILO_COLORS.inkDim).margin({ top: 6, bottom: 24 })

            Column({ space: 18 }) {
              this.point('保存在本机', '情绪、日记、草稿和头像保存在本机；本版本不提供 AI 生成功能或付费会员。首次登录需要联网使用华为认证服务，处理邮箱、验证码或密码及认证所需信息。')
              this.point('由你主动触发', '麦克风仅在你使用语音输入时请求。更换头像、保存卡片和导出日记均由你主动操作。你可以在“我的”管理账号、导出记录或注销账号。系统备份及导出的副本由你另行管理。')
              this.point('同意之前', '请阅读以下全文。同意前不会初始化认证服务或发起登录请求。已有记录和登录状态不会因暂不同意而删除。')
            }
            .width('100%')
            .padding(22)
            .borderRadius(MILO_RADIUS.card)
            .backgroundColor(MILO_COLORS.glass)
            .border({ width: 1, color: MILO_COLORS.glassBorder })

            Row({ space: 10 }) {
              MiloPill({ label: '阅读《隐私政策》', onTap: () => { this.document = 'privacy'; } })
              MiloPill({ label: '阅读《用户协议》', onTap: () => { this.document = 'terms'; } })
            }
            .margin({ top: 16 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 40, bottom: 16 })
        }
        .layoutWeight(1).width('100%').align(Alignment.Top).scrollBar(BarState.Off)

        Column() {
          if (this.declined) {
            Text('你可以继续阅读协议，或关闭应用。未同意前无法登录或进入日记功能。')
              .fontSize(13).lineHeight(22).fontColor(MILO_COLORS.inkHint)
              .textAlign(TextAlign.Center).margin({ bottom: 12 })
          }
          if (this.errorText.length > 0) {
            Text(this.errorText).fontSize(14).fontColor('#efb0b0').margin({ bottom: 12 })
          }
          MiloPrimaryButton({ label: '同意隐私政策与用户协议并继续', onTap: () => this.onAccept() })
          MiloBackLink({ label: '暂不同意', onTap: () => { this.declined = true; } })
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 8, bottom: 20 })
      }
      .width('100%').height('100%').constraintSize({ maxWidth: 480 })
    }
  }
}
