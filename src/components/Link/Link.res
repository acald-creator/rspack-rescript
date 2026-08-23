open Emotion.Css
open Emotion.Utils

module Link = {
  type variant = [#inline | #nav | #subtle]

  let getVariantStyles = (variant: variant) => {
    switch variant {
    | #inline =>
      css({
        "color": Color.primary,
        "textDecoration": "underline",
        "textUnderlineOffset": "0.15em",
        ":hover": {"color": Color.primaryDark},
      })
    | #nav =>
      css({
        "color": Color.textPrimary,
        "textDecoration": "none",
        "fontWeight": "500",
        ":hover": {"color": Color.primary},
      })
    | #subtle =>
      css({
        "color": Color.textSecondary,
        "textDecoration": "none",
        ":hover": {"color": Color.textPrimary},
      })
    }
  }

  @react.component
  let make = (
    ~href: string,
    ~variant: variant=#inline,
    ~newTab: bool=false,
    ~className: string="",
    ~children,
    (),
  ) => {
    let linkClassName = cx([
      css({
        "fontFamily": "inherit",
        "cursor": "pointer",
        "transition": Animate.getDuration("fast") ++ " ease-out",
      }),
      getVariantStyles(variant),
      className,
    ])

    <a
      href={href}
      className={linkClassName}
      target=?{newTab ? Some("_blank") : None}
      rel=?{newTab ? Some("noreferrer") : None}
      onClick={evt => {
        if !newTab {
          evt->ReactEvent.Mouse.preventDefault
          RescriptReactRouter.push(href)
        }
      }}>
      {children}
    </a>
  }
}
