open Emotion.Css
open Emotion.Utils

module Switch = {
  @react.component
  let make = (
    ~checked: bool=false,
    ~onChange: option<bool => unit>=?,
    ~disabled: bool=false,
    ~label: option<string>=?,
    ~ariaLabel: option<string>=?,
    ~className: string="",
    ()
  ) => {
    let trackStyles = css({
      "position": "relative",
      "width": "2.5rem",
      "height": "1.375rem",
      "borderRadius": Border.getRadius("full"),
      "border": "none",
      "padding": "0",
      "flexShrink": "0",
      "cursor": disabled ? "not-allowed" : "pointer",
      "opacity": disabled ? "0.5" : "1",
      "backgroundColor": checked ? Color.primary : Color.border,
      "transition": `background-color ${Animate.getDuration("fast")} ease-out`,
      ":focus-visible": {
        "outline": "none",
        "boxShadow": Shadow.getFocusShadow("primary"),
      },
    })

    let thumbStyles = css({
      "position": "absolute",
      "top": "0.125rem",
      "left": checked ? "1.25rem" : "0.125rem",
      "width": "1.125rem",
      "height": "1.125rem",
      "borderRadius": Border.getRadius("full"),
      "backgroundColor": Color.textInverse,
      "transition": `left ${Animate.getDuration("fast")} ease-out`,
      "pointerEvents": "none",
    })

    let wrapStyles = cx([
      css({
        "display": "inline-flex",
        "alignItems": "center",
        "gap": "0.75rem",
      }),
      className,
    ])

    let handleClick = _evt => {
      if !disabled {
        switch onChange {
        | Some(fn) => fn(!checked)
        | None => ()
        }
      }
    }

    <div className={wrapStyles}>
      <button
        type_="button"
        role="switch"
        ariaChecked={checked ? #"true" : #"false"}
        ariaLabel={switch ariaLabel {
        | Some(text) => text
        | None =>
          switch label {
          | Some(text) => text
          | None => "Toggle"
          }
        }}
        disabled={disabled}
        className={trackStyles}
        onClick={handleClick}>
        <span className={thumbStyles} />
      </button>
      {switch label {
      | Some(text) =>
        <span className={css({"fontSize": "0.875rem", "color": Color.textPrimary})}>
          {React.string(text)}
        </span>
      | None => React.null
      }}
    </div>
  }
}
