import { type MoodState } from '../../core/model/Domain';
import { MILO_COLORS, MILO_RADIUS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloPrimaryButton } from '../ui/MiloButtons';
import { MiloScreenTitle, MiloTopBar } from '../ui/MiloChrome';

/**
 * Note input for the "now" branch. The picked planet leads the page, the
 * chosen words sit under it, and the optional note follows. The content
 * scrolls so the keyboard never pushes the save action off screen.
 */
@Component
export struct NowNoteScreen {
  @State note: string = '';
  mood: MoodState = { valence: 0, labels: [] };
  onSave: (note: string) => void = () => {};
  onBack: () => void = () => {};

  build() {
    Column() {
      MiloTopBar({ onBack: () => this.onBack() })

      Scroll() {
        Column() {
          if (this.mood.emotionId !== undefined) {
            MoodPlanet({ moodId: this.mood.emotionId, planetSize: 132 })
          }

          MiloScreenTitle({
            title: '记下此刻',
            subtitle: this.mood.labels.length > 0 ? this.mood.labels.join(' · ') : '想写多少都可以',
            centered: true,
          })

          TextArea({ placeholder: '此刻的感受…（选填）', text: this.note })
            .onChange((value: string) => {
              this.note = value;
            })
            .width('100%')
            .height(148)
            .padding(18)
            .borderRadius(MILO_RADIUS.card)
            .backgroundColor(MILO_COLORS.glass)
            .border({ width: 1, color: MILO_COLORS.glassBorder })
            .fontColor(MILO_COLORS.ink)
            .fontSize(16)
            .lineHeight(26)
            .placeholderColor('rgba(234,230,255,0.45)')
            .caretColor(MILO_COLORS.inkDim)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 4, bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      MiloPrimaryButton({
        label: '收藏这一刻',
        onTap: () => this.onSave(this.note.trim()),
      })
        .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 8, bottom: 28 })
    }
    .width('100%')
    .height('100%')
  }
}
