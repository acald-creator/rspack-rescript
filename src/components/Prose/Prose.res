open Emotion.Css
open Emotion.Utils

module Prose = {
  let measureStyles = css({
    "maxWidth": "65ch",
    "marginInline": "auto",
    "width": "100%",
  })

  let bodyStyles = css({
    "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
    "fontSize": "clamp(1.1rem, 2cqi, 1.35rem)",
    "lineHeight": "1.8",
    "color": Color.textPrimary,
    "textWrap": "pretty",
  })

  let dropCapStyles = css({
    "& p:first-of-type::first-letter": {
      "float": "left",
      "fontSize": "4.5rem",
      "lineHeight": "0.8",
      "paddingInlineEnd": "0.75rem",
      "paddingBlockStart": "0.2rem",
      "color": Color.primary,
      "fontWeight": "500",
    },
  })

  let paragraphStyles = css({
    "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
    "fontSize": "1.2rem",
    "lineHeight": "1.8",
    "color": Color.textPrimary,
    "margin": "0 0 1.5em",
    "textWrap": "pretty",
  })

  let titleStyles = css({
    "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
    "fontSize": "clamp(2rem, 5cqi, 3.5rem)",
    "fontWeight": "400",
    "letterSpacing": "-0.03em",
    "lineHeight": "1.15",
    "margin": "0 0 1.5rem",
    "textWrap": "balance",
    "color": Color.textPrimary,
  })

  @react.component
  let make = (~dropCap: bool=false, ~className: string="", ~children, ()) => {
    <div
      className={cx([
        measureStyles,
        bodyStyles,
        dropCap ? dropCapStyles : "",
        className,
      ])}>
      {children}
    </div>
  }

  module Title = {
    @react.component
    let make = (~className: string="", ~children, ()) => {
      <h1 className={cx([titleStyles, className])}> {children} </h1>
    }
  }

  module Paragraph = {
    @react.component
    let make = (~className: string="", ~children, ()) => {
      <p className={cx([paragraphStyles, className])}> {children} </p>
    }
  }
}
