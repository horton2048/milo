import { type DiaryEntry, type MoodId } from '../../core/model/Domain';
import { MILO_COLORS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { moodWord } from '../conversation/FallbackGuide';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloScreenTitle, MiloTopBar } from '../ui/MiloChrome';

function formatDate(ts: number): string {
  const d = new Date(ts);
  const month = String(d.getMonth() + 1);
  const day = String(d.getDate());
  const hours = String(d.getHours()).padStart(2, '0');
  const minutes = String(d.getMinutes()).padStart(2, '0');
  return `${month} 月 ${day} 日 ${hours}:${minutes}`;
}

function preview(entry: DiaryEntry): string {
  let text: string;
  if (entry.diary !== undefined && entry.diary.length > 0) {
    text = entry.diary;
  } else if (entry.note !== undefined && entry.note.length > 0) {
    text = entry.note;
  } else if (entry.transcript !== undefined) {
    const userLines: string[] = [];
    for (let index = 0; index < entry.transcript.length; index += 1) {
      const message = entry.transcript[index];
      if (message.role === 'user') {
        userLines.push(message.text);
      }
    }
    text = userLines.join(' ');
  } else {
    text = '';
  }
  text = text.replace(/\s+/g, ' ').trim();
  if (text.length === 0) {
    return '（一次安静的记录）';
  }
  return text.length > 64 ? text.slice(0, 64) + '…' : text;
}

/**
 * The memory corridor. Every saved entry is led by its own planet, so the
 * list reads as a row of small worlds rather than a log of timestamps.
 */
@Component
export struct TimelineScreen {
  @Prop entries: DiaryEntry[] = [];
  onOpen: (entryId: string) => void = () => {};
  onBack: () => void = () => {};

  build() {
    Column() {
      MiloTopBar({ onBack: () => this.onBack() })

      if (this.entries.length === 0) {
        Column() {
          MoodPlanet({ moodId: 'okay', planetSize: 104 })
            .opacity(0.72)
          Text('这里还很安静')
            .fontSize(24)
            .fontFamily('serif')
            .fontWeight(FontWeight.Medium)
            .fontColor(MILO_COLORS.ink)
            .margin({ top: 20 })
          Text('当你收藏了第一段感受，\n它就会在这里亮起来。')
            .fontSize(14)
            .lineHeight(24)
            .fontColor(MILO_COLORS.inkHint)
            .margin({ top: 10 })
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding({ bottom: 72 })
      } else {
        MiloScreenTitle({ title: '回忆长廊', subtitle: `${this.entries.length} 段被收藏的感受` })

        List({ space: 12 }) {
          ForEach(this.entries, (entry: DiaryEntry) => {
            ListItem() {
              Row({ space: 14 }) {
                Stack() {
                  if (entry.mood.emotionId !== undefined) {
                    MoodPlanet({ moodId: entry.mood.emotionId as MoodId, planetSize: 56 })
                  } else {
                    Circle({ width: 40, height: 40 })
                      .fill('rgba(139,124,246,0.28)')
                  }
                }
                .width(56)
                .height(60)

                Column() {
                  Row({ space: 8 }) {
                    Text(moodWord(entry.mood.valence, entry.mood.emotionId))
                      .fontSize(17)
                      .fontFamily('serif')
                      .fontWeight(FontWeight.Medium)
                      .fontColor(MILO_COLORS.inkSoft)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                    Text(entry.kind === 'past' ? (entry.timeMark ?? '过去') : '此刻')
                      .fontColor(MILO_COLORS.inkDim)
                      .fontSize(11)
                      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                      .borderRadius(10)
                      .backgroundColor('rgba(139,124,246,0.16)')
                      .maxLines(1)
                      .constraintSize({ maxWidth: 104 })
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .width('100%')

                  Text(preview(entry))
                    .fontSize(14)
                    .lineHeight(22)
                    .fontColor('rgba(234,230,255,0.72)')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 6 })

                  Text(formatDate(entry.createdAt))
                    .fontSize(11)
                    .fontColor(MILO_COLORS.inkHint)
                    .maxLines(1)
                    .margin({ top: 10 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .padding(16)
              .borderRadius(22)
              .backgroundColor(MILO_COLORS.glass)
              .border({ width: 1, color: MILO_COLORS.glassBorder })
              .onClick(() => this.onOpen(entry.id))
            }
          }, (entry: DiaryEntry) => entry.id)
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, bottom: 24 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
