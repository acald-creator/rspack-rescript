open Emotion.Css
open Emotion.Utils

module Typography = Typography.Typography

@react.component
let make = () => {
  let containerStyles = css({
    "padding": "4rem 1rem 6rem",
    "maxWidth": "680px",
    "margin": "0 auto",
  })

  let sectionStyles = css({
    "borderTop": `1px solid ${Color.border}`,
    "padding": "2rem 0",
  })

  <div className={containerStyles}>
    <Typography.Overline> {React.string("Masthead")} </Typography.Overline>
    <Typography.Display size=#"3xl" className={css({"marginTop": "1rem"})}>
      {React.string("About the journal")}
    </Typography.Display>
    <Typography.Body
      className={css({
        "color": Color.textSecondary,
        "fontStyle": "italic",
        "marginTop": "1.25rem",
      })}>
      {React.string("A place to read entries in full, then sit down at the desk when it is time to write.")}
    </Typography.Body>
    <section className={sectionStyles}>
      <Typography.Heading level=#h2 size=#"2xl">
        {React.string("Reading")}
      </Typography.Heading>
      <Typography.Body className={css({"color": Color.textSecondary})}>
        {React.string("The catalog lists titles and synopses. Each piece has its own page. You do not need an account to read.")}
      </Typography.Body>
    </section>
    <section className={sectionStyles}>
      <Typography.Heading level=#h2 size=#"2xl">
        {React.string("Writing")}
      </Typography.Heading>
      <Typography.Body className={css({"color": Color.textSecondary})}>
        {React.string("The author desk is signed-in. Start a blank page or revise an existing entry, then save it back to the catalog.")}
      </Typography.Body>
    </section>
    <section className={sectionStyles}>
      <Typography.Heading level=#h2 size=#"2xl">
        {React.string("Colophon")}
      </Typography.Heading>
      <Typography.Body className={css({"color": Color.textSecondary, "margin": "0"})}>
        {React.string("Set in Playfair Display and IBM Plex. Built with ReScript, Rspack, React, Relay, and Cosmonexus tokens.")}
      </Typography.Body>
    </section>
  </div>
}
