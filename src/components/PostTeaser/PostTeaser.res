open Emotion.Css
open Emotion.Utils

module Typography = Typography.Typography

module PostTeaser = {
  type size = [#featured | #standard]

  @react.component
  let make = (~id, ~title, ~body, ~authorName, ~createdAt, ~size: size=#standard) => {
    let itemStyles = css({
      "borderBottom": `1px solid ${Color.border}`,
      "paddingBottom": size == #featured ? "2.5rem" : "2rem",
      "marginBottom": size == #featured ? "2.5rem" : "2rem",
    })

    let handleOpen = (evt: ReactEvent.Mouse.t) => {
      evt->ReactEvent.Mouse.preventDefault
      RescriptReactRouter.push("/posts/" ++ id)
    }

    let headingSize = switch size {
    | #featured => #"3xl"
    | #standard => #"2xl"
    }

    let excerptLimit = switch size {
    | #featured => 280
    | #standard => 180
    }

    <article className={itemStyles}>
      {size == #featured
        ? <Typography.Overline className={css({"marginBottom": "0.75rem", "display": "block"})}>
            {React.string("Latest")}
          </Typography.Overline>
        : React.null}
      <div
        className={css({
          "display": "flex",
          "gap": "0.5rem",
          "alignItems": "center",
          "marginBottom": "0.75rem",
        })}>
        <Typography.Overline> {React.string(authorName)} </Typography.Overline>
        <span className={css({"color": Color.textSecondary, "fontSize": "0.75rem"})}>
          {React.string({`\u00B7`})}
        </span>
        <Typography.Overline> {React.string(DateFormat.formatShort(createdAt))} </Typography.Overline>
      </div>
      <a
        href={"/posts/" ++ id}
        onClick={handleOpen}
        className={css({
          "color": "inherit",
          "textDecoration": "none",
        })}>
        <Typography.Heading level=#h2 size=headingSize>
          {React.string(title)}
        </Typography.Heading>
      </a>
      <Typography.Body className={css({"color": Color.textSecondary, "margin": "0.75rem 0 0"})}>
        {React.string(Excerpt.fromBody(body, ~limit=excerptLimit))}
      </Typography.Body>
      <a
        href={"/posts/" ++ id}
        onClick={handleOpen}
        className={css({
          "display": "inline-block",
          "marginTop": "1rem",
          "color": Color.primary,
          "fontSize": "0.75rem",
          "letterSpacing": "0.08em",
          "textTransform": "uppercase",
          "textDecoration": "none",
          "fontWeight": "600",
        })}>
        {React.string(size == #featured ? "Read the entry" : "Continue reading")}
      </a>
    </article>
  }
}
