---
name: Academic Executive
colors:
  surface: '#f8f9ff'
  surface-dim: '#ccdbf4'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e6eeff'
  surface-container-high: '#dde9ff'
  surface-container-highest: '#d5e3fd'
  on-surface: '#0d1c2f'
  on-surface-variant: '#444748'
  inverse-surface: '#233144'
  inverse-on-surface: '#ebf1ff'
  outline: '#747878'
  outline-variant: '#c4c7c7'
  surface-tint: '#5f5e5e'
  primary: '#181919'
  on-primary: '#ffffff'
  primary-container: '#2d2d2d'
  on-primary-container: '#959494'
  inverse-primary: '#c8c6c6'
  secondary: '#735c00'
  on-secondary: '#ffffff'
  secondary-container: '#fed65b'
  on-secondary-container: '#745c00'
  tertiary: '#181814'
  on-tertiary: '#ffffff'
  tertiary-container: '#2d2d28'
  on-tertiary-container: '#96948d'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e4e2e1'
  primary-fixed-dim: '#c8c6c6'
  on-primary-fixed: '#1b1c1c'
  on-primary-fixed-variant: '#474747'
  secondary-fixed: '#ffe088'
  secondary-fixed-dim: '#e9c349'
  on-secondary-fixed: '#241a00'
  on-secondary-fixed-variant: '#574500'
  tertiary-fixed: '#e5e2da'
  tertiary-fixed-dim: '#c9c6bf'
  on-tertiary-fixed: '#1c1c17'
  on-tertiary-fixed-variant: '#474741'
  background: '#f8f9ff'
  on-background: '#0d1c2f'
  surface-variant: '#d5e3fd'
typography:
  display-lg:
    fontFamily: Manrope
    fontSize: 48px
    fontWeight: '800'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Manrope
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  title-lg:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Work Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Work Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Work Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 20px
  lg: 32px
  xl: 48px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 40px
---

## Brand & Style
The design system is engineered for school owners and HR directors, prioritizing a "Premium Warm SaaS" aesthetic. It balances the structural reliability of **Material 3** with a sophisticated, academic warmth. The brand personality is authoritative yet approachable, replacing the cold, clinical feel of traditional enterprise software with a palette that evokes stationery, ivory halls, and high-end institutional branding.

The style is **Modern Corporate** with a tactile edge. It uses generous whitespace, high-contrast typography, and a "Mobile-First Executive" philosophy—ensuring that dense workforce data remains legible and actionable on handheld devices while feeling expansive on desktops.

## Colors
The color palette is grounded in **Warm Ivory (#FDFCF8)** to reduce eye strain and provide a premium "paper" feel. 
- **Primary (Dark Charcoal):** Used for critical actions, navigation headers, and primary buttons to ensure maximum authority.
- **Secondary (Soft Gold):** Reserved for highlights, active states, and success indicators that require a sophisticated touch.
- **Tertiary (Soft Beige):** Used for structural surfaces like sidebars or secondary containers to provide subtle depth without heavy borders.
- **Typography (Dark Slate):** Provides high legibility against the warm background, appearing softer and more professional than pure black.

## Typography
The typography system pairs **Manrope** for headlines with **Work Sans** for UI and body text. 
- **Manrope** provides a modern, geometric structure that feels "executive" and high-tech.
- **Work Sans** ensures that tabular data, employee records, and administrative lists remain highly readable at small sizes.
- **Hierarchy:** Use `display-lg` for dashboard overviews (e.g., total student count). Use `label-md` with uppercase styling for section headers in the sidebar or small metadata in cards.

## Layout & Spacing
Following Material 3 principles, the layout uses a **fluid grid** that adapts from a single-column mobile view to a multi-pane desktop dashboard.
- **Mobile:** 4-column grid with 16px margins. Primary navigation is via a bottom bar or a "Floating Action Button" (FAB).
- **Desktop/Tablet:** 12-column grid with 40px margins and a fixed 280px left navigation rail.
- **Spacing Rhythm:** A 4px/8px baseline grid is used. Cards and containers use a standard `md` (20px) padding to ensure content doesn't feel cramped, reflecting a "spacious" premium feel.

## Elevation & Depth
Depth is created through **Tonal Layering** supplemented by soft, diffused shadows. 
- **Level 0 (Background):** Warm Ivory.
- **Level 1 (Sub-containers):** Soft Beige surfaces with no shadow, used for inset content.
- **Level 2 (Primary Cards):** Warm White surfaces with a very soft shadow (Y: 4px, Blur: 12px, Opacity: 4% Black). This is the standard for workforce cards and data widgets.
- **Level 3 (Modals/Overlays):** Elevated Warm White with a more pronounced shadow (Y: 8px, Blur: 24px, Opacity: 8% Black) to focus user attention.
No harsh borders are used; depth is communicated solely through color contrast and elevation.

## Shapes
In alignment with the modern Flutter/Material 3 aesthetic, the design system utilizes high-radius corners to soften the professional tone. 
- **Large Components:** Dashboard cards, modals, and main containers use a **20px** radius (`rounded-xl`).
- **Standard Components:** Buttons, input fields, and dropdowns use a **12px** radius (`rounded-lg`).
- **Small Components:** Chips and badges use a **pill-shape** (fully rounded) to contrast against the more geometric card structures.

## Components
- **Buttons:** Primary buttons are **Dark Charcoal** with white text. Hover states should introduce a subtle Soft Gold border or underglow. Secondary buttons use the Soft Beige background with Dark Slate text.
- **Cards:** Must be **Warm White** with 20px corners and Level 2 elevation. Every card should have a standard 20px internal padding.
- **Input Fields:** Use "Filled" Material 3 style with a **Soft Beige** fill and a bottom-only stroke in Soft Gold when focused.
- **Chips/Status:** Use Soft Gold background at 15% opacity with Dark Slate text for "Pending" or "Active" labels to maintain the premium palette.
- **Data Tables:** Remove vertical borders. Use horizontal dividers in a very faint Beige. The header row should be styled with `label-md` typography.
- **Navigation:** The sidebar should use the **Soft Beige** surface to distinguish it from the main **Warm Ivory** canvas.