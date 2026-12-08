import { ECHO_SELECTOR_MOODS, getMoodDescriptorWords, type MoodDefinition, type MoodId } from '../../core/model/Moods';
import { MILO_COLORS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MoodOrbitCarousel } from '../mood/MoodOrbitCarousel';
import { MoodPlanet } from '../mood/MoodPlanet';
import { MiloPrimaryButton, MILO_EASE } from '../ui/MiloButtons';
import { MiloPill, MiloScreenTitle, MiloTopBar } from '../ui/MiloChrome';
import { Haptics } from '../../core/system/Haptics';
import { gestureLocalPoint } from '../mood/GesturePoint';

// Web word ring: 360px dial, 136px word radius — scaled to the 377vp screen.
const RING_SIZE = 330;
const RING_CENTER = RING_SIZE / 2;
const WORD_RADIUS = 128;
const PLANET_SIZE = 144;
const MAX_PICKED_WORDS = 3;

type HomeStep = 'feel' | 'word';

/**
 * Two-step selector. Step one is the echo orbit carousel with the
 *「就是这种感觉」primary action; step two is the rotating word ring where up
 * to three descriptor labels can be collected (shown as removable pills)
 * before continuing. The dial and ring themselves are the app's signature
 * and are left exactly as designed; only the frame around them is laid out
 * here.
 */
@Component
export struct HomeScreen {
  @Prop entryCount: number = 0;
  @State step: HomeStep = 'feel';
  @State activeMoodIndex: number = 3;
  @State ringAngle: number = 0;
  @State smooth: boolean = false;
  @State pickedWords: string[] = [];
  onNext: (moodId: MoodId, labels: string[]) => void = () => {};
  onOpenTimeline: () => void = () => {};
  onOpenAccount: () => void = () => {};
  private haptics: Haptics = new Haptics();
  private lastDragAngle: number = 0;
  private hasDragPoint: boolean = false;

  private activeMood(): MoodDefinition {
    return ECHO_SELECTOR_MOODS[this.activeMoodIndex];
  }

  private descriptorWords(): string[] {
    const mood = this.activeMood();
    return getMoodDescriptorWords(mood.id, mood.valence);
  }

  private wordStepAngle(): number {
    const count = this.descriptorWords().length;
    return count > 0 ? 360 / count : 360;
  }

  private focusIndex(): number {
    const words = this.descriptorWords();
    const step = this.wordStepAngle();
    let best = 0;
    let bestDiff = 361;
    for (let index = 0; index < words.length; index += 1) {
      let a = (index * step - 90 + this.ringAngle) % 360;
      if (a < 0) {
        a += 360;
      }
      const diff = Math.min(Math.abs(a - 270), 360 - Math.abs(a - 270));
      if (diff < bestDiff) {
        bestDiff = diff;
        best = index;
      }
    }
    return best;
  }

  private isPicked(word: string): boolean {
    for (let index = 0; index < this.pickedWords.length; index += 1) {
      if (this.pickedWords[index] === word) {
        return true;
      }
    }
    return false;
  }

  private toggleWord(word: string): void {
    const next: string[] = [];
    let removed = false;
    for (let index = 0; index < this.pickedWords.length; index += 1) {
      if (this.pickedWords[index] !== word) {
        next.push(this.pickedWords[index]);
      } else {
        removed = true;
      }
    }
    if (!removed && this.pickedWords.length < MAX_PICKED_WORDS) {
      next.push(word);
    }
    if (next.length !== this.pickedWords.length || removed) {
      this.haptics.selection();
      this.pickedWords = next;
    }
  }

  private dragAngle(event: GestureEvent): number | null {
    const point = gestureLocalPoint(event);
    if (point === null || Math.hypot(point.y - RING_CENTER, point.x - RING_CENTER) < 12) return null;
    return Math.atan2(point.y - RING_CENTER, point.x - RING_CENTER) * 180 / Math.PI;
  }

  private settleRing(): void {
    const step = this.wordStepAngle();
    const target = Math.round(this.ringAngle / step) * step;
    this.smooth = true;
    this.getUIContext().animateTo({ duration: 400, curve: MILO_EASE }, () => {
      this.ringAngle = target;
    });
  }

  private goStep(step: HomeStep): void {
    // Every trip from the mood dial begins a fresh word selection.
    this.pickedWords = [];
    this.getUIContext().animateTo({ duration: 420, curve: MILO_EASE }, () => {
      this.step = step;
    });
    if (step === 'word') {
      this.ringAngle = 0;
      this.smooth = false;
    }
  }

  build() {
    Column() {
      if (this.step === 'feel') {
        Row({ space: 8 }) {
          Text('MILO')
            .fontSize(18)
            .fontFamily('serif')
            .fontWeight(FontWeight.Medium)
            .fontColor(MILO_COLORS.ink)
            .letterSpacing(5)
          Blank()
          MiloPill({
            label: this.entryCount > 0 ? `回忆 · ${this.entryCount}` : '回忆',
            onTap: () => this.onOpenTimeline(),
          })
          MiloPill({ label: '我的', onTap: () => this.onOpenAccount() })
        }
        .width('100%')
        .height(48)
        .padding({ left: MILO_SPACING.edge, right: 20 })
        .margin({ top: 8 })

        MiloScreenTitle({
          title: '此刻，你感受到的是？',
          subtitle: '转动圆环，停在最贴近的那颗星',
          centered: true,
        })

        Blank()
        MoodOrbitCarousel({
          onSelect: (index: number) => {
            this.activeMoodIndex = index;
          },
          onActiveChange: (index: number) => {
            this.activeMoodIndex = index;
          },
        })
        Blank()

        MiloPrimaryButton({
          label: '就是这种感觉',
          onTap: () => this.goStep('word'),
        })
          .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, bottom: 28 })
      } else {
        MiloTopBar({ title: this.activeMood().labels[0], onBack: () => this.goStep('feel') })

        MiloScreenTitle({
          title: '如果要给它一个名字',
          subtitle: '转动词环，轻点收下，最多三个',
          centered: true,
        })

        Blank()

        Stack() {
          MoodPlanet({ moodId: this.activeMood().id, planetSize: PLANET_SIZE })

          ForEach(this.descriptorWords(), (word: string, index: number) => {
            Stack({ alignContent: Alignment.TopEnd }) {
              Text(word)
                .fontSize(this.wordHighlighted(word, index) ? 19 : 14)
                .fontFamily(this.wordHighlighted(word, index) ? 'serif' : 'sans-serif')
                .fontWeight(this.wordHighlighted(word, index) ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(this.wordColor(word, index))
                .textShadow(
                  this.wordHighlighted(word, index)
                    ? { radius: 18, color: 'rgba(255,255,255,0.45)' }
                    : { radius: 0, color: 'rgba(0,0,0,0)' },
                )
                .letterSpacing(1)
                .width('100%')
                .height('100%')
                .textAlign(TextAlign.Center)
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
              if (this.isPicked(word)) {
                Circle({ width: 5, height: 5 })
                  .fill('#b9aefc')
                  .shadow({ radius: 8, color: '#b9aefc' })
                  .offset({ x: -4, y: 4 })
              }
            }
            .width(84)
            .height(40)
            .markAnchor({ x: '50%', y: '50%' })
            .position({ x: this.wordX(index), y: this.wordY(index) })
            .onClick(() => {
              this.toggleWord(word);
            })
          }, (word: string) => word)
        }
        .width(RING_SIZE)
        .height(RING_SIZE)
        .gesture(
          PanGesture({ fingers: 1 })
            .onActionStart((event: GestureEvent) => {
              this.smooth = false;
              const angle = this.dragAngle(event);
              this.hasDragPoint = angle !== null;
              if (angle !== null) this.lastDragAngle = angle;
            })
            .onActionUpdate((event: GestureEvent) => {
              const angle = this.dragAngle(event);
              if (angle === null) return;
              if (!this.hasDragPoint) {
                this.hasDragPoint = true;
                this.lastDragAngle = angle;
                return;
              }
              let delta = angle - this.lastDragAngle;
              if (delta > 180) {
                delta -= 360;
              }
              if (delta < -180) {
                delta += 360;
              }
              this.ringAngle += delta;
              this.lastDragAngle = angle;
            })
            .onActionEnd(() => {
              this.hasDragPoint = false;
              this.settleRing();
            })
            .onActionCancel(() => {
              this.hasDragPoint = false;
              this.settleRing();
            }),
        )

        Blank()

        Row({ space: 8 }) {
          if (this.pickedWords.length > 0) {
            ForEach(this.pickedWords, (word: string) => {
              MiloPill({ label: word, tinted: true, onTap: () => this.toggleWord(word) })
            }, (word: string) => word)
          } else {
            Text('感受不必都有名字，也可以直接继续')
              .fontSize(13)
              .fontColor(MILO_COLORS.inkHint)
          }
        }
        .height(34)
        .justifyContent(FlexAlign.Center)
        .margin({ top: 8, bottom: 20 })

        MiloPrimaryButton({
          label: '继续',
          onTap: () => {
            const labels = this.pickedWords.slice();
            this.pickedWords = [];
            this.step = 'feel';
            this.onNext(this.activeMood().id, labels);
          },
        })
          .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, bottom: 28 })
      }
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.Transparent)
  }

  private wordColor(word: string, index: number): string {
    if (this.wordHighlighted(word, index)) {
      return '#ffffff';
    }
    return 'rgba(234,230,255,0.60)';
  }

  private wordHighlighted(word: string, index: number): boolean {
    return this.isPicked(word) || index === this.focusIndex();
  }

  private wordX(index: number): number {
    const angle = (index * this.wordStepAngle() - 90 + this.ringAngle) * Math.PI / 180;
    return RING_CENTER + Math.cos(angle) * WORD_RADIUS;
  }

  private wordY(index: number): number {
    const angle = (index * this.wordStepAngle() - 90 + this.ringAngle) * Math.PI / 180;
    return RING_CENTER + Math.sin(angle) * WORD_RADIUS;
  }
}
