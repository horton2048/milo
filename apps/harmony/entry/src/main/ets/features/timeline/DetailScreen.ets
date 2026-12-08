import { type ChatMessage, type DiaryEntry, type MoodId } from '../../core/model/Domain';
import { MILO_COLORS, MILO_RADIUS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { moodWord } from '../conversation/FallbackGuide';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloPrimaryButton } from '../ui/MiloButtons';
import { MiloTopBar } from '../ui/MiloChrome';

function formatDate(ts: number): string {
  const d = new Date(ts);
  return `${d.getFullYear()} 年 ${d.getMonth() + 1} 月 ${d.getDate()} 日`;
}

/**
 * One memory, read like a page: its planet, when it was from, the words that
 * named it, then the writing. Everything scrolls; the card action stays
 * pinned. Letting go of an entry asks first — it cannot be undone.
 */
@Component
export struct DetailScreen {
  @State showChat: boolean = false;
  entry: DiaryEntry | undefined = undefined;
  onCard: (entryId: string) => void = () => {};
  onBack: () => void = () => {};
  onRemove: (entryId: string) => void = () => {};

  private writing(): string {
    const entry = this.entry;
    if (entry === undefined) {
      return '';
    }
    if (entry.diary !== undefined && entry.diary.trim().length > 0) {
      return entry.diary;
    }
    if (entry.note !== undefined && entry.note.trim().length > 0) {
      return entry.note;
    }
    return '';
  }

  private moodLine(): string {
    const entry = this.entry;
    if (entry === undefined) {
      return '';
    }
    const word = moodWord(entry.mood.valence, entry.mood.emotionId);
    const parts: string[] = [word];
    for (let index = 0; index < entry.mood.labels.length; index += 1) {
      if (entry.mood.labels[index] !== word) {
        parts.push(entry.mood.labels[index]);
      }
    }
    return parts.join(' · ');
  }

  private confirmRemove(): void {
    const entry = this.entry;
    if (entry === undefined) {
      return;
    }
    this.getUIContext().showAlertDialog({
      title: '放下这段回忆？',
      message: '它会从这台设备上删除，无法恢复。已保存到图库的卡片不受影响。',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '放下', action: () => this.onRemove(entry.id) },
    });
  }

  build() {
    Column() {
      MiloTopBar({
        title: this.entry !== undefined ? formatDate(this.entry.createdAt) : '',
        actionLabel: this.entry !== undefined ? '放下' : '',
        onBack: () => this.onBack(),
        onAction: () => this.confirmRemove(),
      })

      if (this.entry === undefined) {
        Column() {
          Text('这段回忆已经飘走了。')
            .fontSize(14)
            .fontColor(MILO_COLORS.inkHint)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            if (this.entry.mood.emotionId !== undefined) {
              MoodPlanet({ moodId: this.entry.mood.emotionId as MoodId, planetSize: 128 })
            }

            Text(this.entry.kind === 'past' ? (this.entry.timeMark ?? '过去的某一天') : '此刻')
              .fontSize(28)
              .lineHeight(38)
              .fontFamily('serif')
              .fontWeight(FontWeight.Medium)
              .fontColor(MILO_COLORS.ink)
              .textAlign(TextAlign.Center)
              .margin({ top: 12 })
            Text(this.moodLine())
              .fontSize(14)
              .lineHeight(22)
              .fontColor(MILO_COLORS.inkDim)
              .textAlign(TextAlign.Center)
              .margin({ top: 6 })

            if (this.writing().length > 0) {
              Text(this.writing())
                .width('100%')
                .padding({ left: 22, right: 22, top: 22, bottom: 22 })
                .borderRadius(MILO_RADIUS.card)
                .backgroundColor(MILO_COLORS.glass)
                .border({ width: 1, color: MILO_COLORS.glassBorder })
                .fontColor('rgba(240,236,255,0.92)')
                .fontFamily('serif')
                .fontSize(16)
                .lineHeight(30)
                .margin({ top: 24 })
            }

            if (this.entry.transcript !== undefined && this.entry.transcript.length > 0) {
              Text(this.showChat ? '收起当时的对话' : '看看当时的对话')
                .fontSize(14)
                .fontColor(MILO_COLORS.inkDim)
                .height(44)
                .padding({ left: 16, right: 16 })
                .margin({ top: 12 })
                .onClick(() => {
                  this.showChat = !this.showChat;
                })
              if (this.showChat) {
                Column({ space: 10 }) {
                  ForEach(this.entry.transcript, (message: ChatMessage) => {
                    Row() {
                      Text(message.text)
                        .padding({ left: 15, right: 15, top: 11, bottom: 11 })
                        .borderRadius(18)
                        .backgroundColor(message.role === 'user' ? 'rgba(255,255,255,0.09)' : 'rgba(139,124,246,0.14)')
                        .fontColor(MILO_COLORS.inkSoft)
                        .fontSize(14)
                        .lineHeight(22)
                        .constraintSize({ maxWidth: '84%' })
                    }
                    .width('100%')
                    .justifyContent(message.role === 'user' ? FlexAlign.End : FlexAlign.Start)
                  }, (message: ChatMessage, index: number) => `${index}-${message.ts}-${message.role}`)
                }
                .width('100%')
                .margin({ top: 4 })
              }
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 8, bottom: 24 })
        }
        .layoutWeight(1)
        .width('100%')
        .align(Alignment.Top)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        MiloPrimaryButton({
          label: '生成回忆卡片',
          onTap: () => {
            if (this.entry !== undefined) {
              this.onCard(this.entry.id);
            }
          },
        })
          .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 8, bottom: 28 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
