import { MILO_COLORS, MILO_SPACING } from '../../core/theme/MiloTheme';
import { MiloBackNode } from './MiloButtons';

/**
 * One header grammar for every screen: a 48vp bar with the glass back node on
 * the left, a quiet caption that stays optically centred regardless of what
 * sits beside it, and at most one text action on the right.
 */
@Component
export struct MiloTopBar {
  @Prop title: string = '';
  @Prop showBack: boolean = true;
  @Prop actionLabel: string = '';
  onBack: () => void = () => {};
  onAction: () => void = () => {};

  build() {
    Stack() {
      if (this.title.length > 0) {
        Text(this.title)
          .fontSize(13)
          .fontColor(MILO_COLORS.inkDim)
          .letterSpacing(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ left: 64, right: 64 })
      }
      Row() {
        if (this.showBack) {
          MiloBackNode({ onTap: () => this.onBack() })
        }
        Blank()
        if (this.actionLabel.length > 0) {
          Text(this.actionLabel)
            .fontSize(13)
            .fontColor(MILO_COLORS.inkHint)
            .height(38)
            .padding({ left: 8, right: 4 })
            .onClick(() => this.onAction())
        }
      }
      .width('100%')
    }
    .width('100%')
    .height(48)
    .padding({ left: 20, right: 20 })
    .margin({ top: 8 })
  }
}

/**
 * Screen heading: serif title with one line of guidance. Content screens read
 * left-aligned like a page of a journal; screens built around a planet centre
 * the heading on the planet's axis instead.
 */
@Component
export struct MiloScreenTitle {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop centered: boolean = false;

  build() {
    Column() {
      Text(this.title)
        .fontSize(28)
        .lineHeight(38)
        .fontFamily('serif')
        .fontWeight(FontWeight.Medium)
        .fontColor(MILO_COLORS.ink)
        .textAlign(this.centered ? TextAlign.Center : TextAlign.Start)
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(14)
          .lineHeight(22)
          .fontColor(MILO_COLORS.inkHint)
          .textAlign(this.centered ? TextAlign.Center : TextAlign.Start)
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .alignItems(this.centered ? HorizontalAlign.Center : HorizontalAlign.Start)
    .padding({ left: MILO_SPACING.edge, right: MILO_SPACING.edge, top: 12, bottom: 24 })
  }
}

/** Small glass capsule used for secondary navigation and picked tags. */
@Component
export struct MiloPill {
  @Prop label: string = '';
  @Prop tinted: boolean = false;
  onTap: () => void = () => {};

  build() {
    Text(this.label)
      .fontSize(13)
      .fontColor(MILO_COLORS.inkSoft)
      .maxLines(1)
      .height(34)
      .padding({ left: 14, right: 14 })
      .borderRadius(17)
      .backgroundColor(this.tinted ? 'rgba(139,124,246,0.22)' : 'rgba(255,255,255,0.07)')
      .border({ width: 1, color: this.tinted ? 'rgba(139,124,246,0.6)' : 'rgba(255,255,255,0.12)' })
      .onClick(() => this.onTap())
  }
}
