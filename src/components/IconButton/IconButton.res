open Emotion.Css
open Emotion.Utils

module IconButton = {
  type variant = [#ghost | #primary]
  type size = [#sm | #md]

  let sizeValue = (size: size) => {
    switch size {
    | #sm => "2.25rem"
    | #md => "2.5rem"
    }
  }

  @react.component
  let make = (
    ~label: string,
    ~variant: variant=#ghost,
    ~size: size=#md,
    ~disabled: bool=false,
    ~onClick: option<ReactEvent.Mouse.t => unit>=?,
    ~className: string="",
    ~children,
    (),
  ) => {
    let dim = sizeValue(size)
    let variantStyles = switch variant {
    | #ghost =>
      css({
        "backgroundColor": "transparent",
        "color": Color.textSecondary,
        ":hover": {
          "backgroundColor": Color.bgSecondary,
          "color": Color.textPrimary,
        },
      })
    | #primary =>
      css({
        "backgroundColor": Color.primary,
        "color": Color.textInverse,
        ":hover": {"backgroundColor": Color.primaryDark},
      })
    }

    <button
      type_="button"
      ariaLabel={label}
      disabled={disabled}
      ?onClick
      className={cx([
        css({
          "display": "grid",
          "placeItems": "center",
          "width": dim,
          "height": dim,
          "padding": "0",
          "border": "none",
          "borderRadius": Border.getRadius("full"),
          "cursor": "pointer",
          "fontFamily": "inherit",
          "fontSize": size == #sm ? "0.875rem" : "1rem",
          "transition": Animate.getDuration("fast") ++ " ease-out",
          "outline": "none",
          ":focus-visible": {"boxShadow": Shadow.getFocusShadow("primary")},
          ":disabled": {
            "opacity": "0.5",
            "cursor": "not-allowed",
          },
        }),
        variantStyles,
        className,
      ])}>
      {children}
    </button>
  }
}
