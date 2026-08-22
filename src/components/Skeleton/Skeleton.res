open Emotion.Css
open Emotion.Utils

module Skeleton = {
  type variant = [#line | #title | #block | #circle]

  let pulse = keyframes({
    "0%": {"opacity": "1"},
    "50%": {"opacity": "0.4"},
    "100%": {"opacity": "1"},
  })

  let barClass = (~width, ~height, ~radius, ~className) =>
    cx([
      css({
        "display": "block",
        "width": width,
        "height": height,
        "borderRadius": radius,
        "backgroundColor": Color.bgElevated,
        "animation": pulse ++ " 1.4s ease-in-out infinite",
      }),
      className,
    ])

  @react.component
  let make = (
    ~variant: variant=#line,
    ~width: option<string>=?,
    ~height: option<string>=?,
    ~className: string="",
    ()
  ) => {
    let (defaultWidth, defaultHeight, radius) = switch variant {
    | #line => ("100%", "0.75rem", Border.getRadius("sm"))
    | #title => ("60%", "1.5rem", Border.getRadius("sm"))
    | #block => ("100%", "6rem", Border.getRadius("md"))
    | #circle => ("2.5rem", "2.5rem", Border.getRadius("full"))
    }

    <span
      className={barClass(
        ~width=switch width {
        | Some(w) => w
        | None => defaultWidth
        },
        ~height=switch height {
        | Some(h) => h
        | None => defaultHeight
        },
        ~radius=radius,
        ~className,
      )}
      ariaHidden=true
    />
  }

  module Stack = {
    @react.component
    let make = (~count: int=3, ~className: string="", ()) => {
      let lines = Array.fromInitializer(~length=count, i => i)
      <div
        className={cx([
          css({
            "display": "flex",
            "flexDirection": "column",
            "gap": "0.65rem",
          }),
          className,
        ])}>
        {lines
        ->Array.map(i => {
          let width = i === count - 1 ? "72%" : "100%"
          <span
            key={Int.toString(i)}
            ariaHidden=true
            className={barClass(
              ~width,
              ~height="0.75rem",
              ~radius=Border.getRadius("sm"),
              ~className="",
            )}
          />
        })
        ->React.array}
      </div>
    }
  }
}
