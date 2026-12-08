import { type MoodState } from '../../core/model/Domain';
import { MILO_COLORS, MILO_RADIUS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloScreenTitle, MiloTopBar } from '../ui/MiloChrome';

/**
 * The fork between "now" and "past". Two equal cards — the quiet glass one
 * for the present, the violet one for an echo from before — each with a
 * single arrow so the whole card reads as one action.
 */
@Component
export struct ClassifyScreen {
  mood: MoodState = { valence: 0, labels: [] };
  onNow: () => void = () => {};
  onPast: () => void = () => {};
  onBack: () => void = () => {};

  @Builder
  forkCard(title: string, detail: string, echo: boolean) {
    Row({ space: 16 }) {
      Column() {
        Text(title)
          .fontSize(20)
          .fontFamily('serif')
          .fontWeight(FontWeight.Medium)
          .fontColor(echo ? MILO_COLORS.inkDim : MILO_COLORS.ink)
        Text(detail)
          .fontSize(14)
          .lineHeight(22)
          .fontColor(MILO_COLORS.inkHint)
          .margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('→')
        .fontSize(18)
        .fontColor(echo ? MILO_COLORS.inkDim : 'rgba(238,234,255,0.78)')
    }
    .width('100%')
    .constraintSize({ minHeight: 112 })
    .alignItems(VerticalAlign.Center)
    .padding({ left: 24, right: 24, top: 24, bottom: 24 })
    .borderRadius(MILO_RADIUS.card)
    .backgroundColor(echo ? 'rgba(139,124,246,0.10)' : MILO_COLORS.glass)
    .border({ width: 1, color: echo ? 'rgba(139,124,246,0.40)' : MILO_COLORS.glassBorder })
  }

  build() {
    Column() {
      MiloTopBar({ onBack: () => this.onBack() })
      MiloScreenTitle({ title: '这份感受，来自哪里？', subtitle: '选一个方向，随时可以返回重选' })

      Column({ space: 14 }) {
        Column() {
          this.forkCard('它属于此刻', '写下现在的心情，留一句话就好', false)
        }
        .width('100%')
        .onClick(() => this.onNow())

        Column() {
          this.forkCard('它来自过去', '回到想起的那段时光，慢慢聊', true)
        }
        .width('100%')
        .onClick(() => this.onPast())
      }
      .width('100%')
      .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge })

      Blank()
      if (this.mood.emotionId !== undefined) {
        MoodPlanet({ moodId: this.mood.emotionId, planetSize: 132 })
          .opacity(0.9)
        if (this.mood.labels.length > 0) {
          Text(this.mood.labels.join(' · '))
            .fontSize(13)
            .fontColor(MILO_COLORS.inkHint)
            .letterSpacing(1)
            .margin({ top: 4 })
        }
      }
      Blank()
    }
    .width('100%')
    .height('100%')
  }
}
