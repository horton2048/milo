import { MILO_COLORS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MiloPrimaryButton } from '../ui/MiloButtons';
import { MiloScreenTitle, MiloTopBar } from '../ui/MiloChrome';
import { Haptics } from '../../core/system/Haptics';

const PRESETS: string[] = [
  '昨天',
  '上个星期',
  '几个月前',
  '去年这个时候',
  '去年夏天',
  '几年前',
  '大学时光',
  '刚工作那会儿',
  '少年时代',
  '小时候',
];

/**
 * Time picker for the "past" branch: a left-aligned wrap of preset chips,
 * a free-text field for anything the presets miss, and the primary action
 * pinned below the scrolling content.
 */
@Component
export struct PastTimeScreen {
  @State picked: string = '';
  @State custom: string = '';
  onNext: (timeMark: string) => void = () => {};
  onBack: () => void = () => {};
  private haptics: Haptics = new Haptics();

  private mark(): string {
    const trimmed = this.custom.trim();
    return trimmed.length > 0 ? trimmed : this.picked;
  }

  private isOn(preset: string): boolean {
    return this.picked === preset && this.custom.trim().length === 0;
  }

  build() {
    Column() {
      MiloTopBar({ onBack: () => this.onBack() })

      Scroll() {
        Column() {
          MiloScreenTitle({ title: '那是什么时候的事？', subtitle: '大概的时间就好，不必精确' })

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
            ForEach(PRESETS, (preset: string) => {
              Text(preset)
                .fontSize(14)
                .height(40)
                .padding({ left: 18, right: 18 })
                .margin({ right: 10, bottom: 10 })
                .borderRadius(20)
                .fontColor(this.isOn(preset) ? MILO_COLORS.inkSoft : 'rgba(234,230,255,0.72)')
                .backgroundColor(this.isOn(preset) ? 'rgba(139,124,246,0.22)' : MILO_COLORS.glass)
                .border({
                  width: 1,
                  color: this.isOn(preset) ? 'rgba(139,124,246,0.8)' : MILO_COLORS.glassBorder,
                })
                .onClick(() => {
                  this.haptics.selection();
                  this.picked = preset;
                  this.custom = '';
                })
            }, (preset: string) => preset)
          }
          .width('100%')
          .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge - 10 })

          Text('或者，用你自己的说法')
            .fontSize(13)
            .fontColor(MILO_COLORS.inkHint)
            .width('100%')
            .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge })
            .margin({ top: 18, bottom: 10 })

          TextInput({ placeholder: '比如，高三的雨季', text: this.custom })
            .onChange((value: string) => {
              this.custom = value;
            })
            .height(52)
            .padding({ left: 18, right: 18 })
            .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge })
            .borderRadius(26)
            .backgroundColor(MILO_COLORS.glass)
            .border({ width: 1, color: MILO_COLORS.glassBorder })
            .fontColor(MILO_COLORS.ink)
            .fontSize(15)
            .placeholderColor('rgba(234,230,255,0.45)')
            .placeholderFont({ size: 14 })
            .caretColor(MILO_COLORS.inkDim)
        }
        .width('100%')
        .padding({ bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      MiloPrimaryButton({
        label: '回到那时',
        active: this.mark().length > 0,
        onTap: () => {
          const value = this.mark();
          if (value.length > 0) {
            this.onNext(value);
          }
        },
      })
        .margin({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 8, bottom: 28 })
    }
    .width('100%')
    .height('100%')
  }
}
