open Emotion.Css
open Emotion.Utils

module Components = {
  module Button = Button.Button
  module Input = Input.Input
  module Textarea = Textarea.Textarea
  module Select = Select.Select
  module Switch = Switch.Switch
  module Card = Card.Card
  module Typography = Typography.Typography
  module Divider = Divider.Divider
  module Avatar = Avatar.Avatar
  module Badge = Badge.Badge
  module Blockquote = Blockquote.Blockquote
  module Alert = Alert.Alert
  module Tabs = Tabs.Tabs
  module Skeleton = Skeleton.Skeleton
  module Link = Link.Link
  module Stack = Stack.Stack
  module FormField = FormField.FormField
  module Prose = Prose.Prose
  module ArticleMeta = ArticleMeta.ArticleMeta
  module IconButton = IconButton.IconButton
  module Chip = Chip.Chip
}

module DemoCard = {
  @react.component
  let make = (~title, ~children) => {
    <Components.Card variant=#outlined className={css({"minWidth": "0"})}>
      <Components.Card.Header>
        <Components.Typography.Heading level=#h3>
          {React.string(title)}
        </Components.Typography.Heading>
      </Components.Card.Header>
      <Components.Card.Body> {children} </Components.Card.Body>
    </Components.Card>
  }
}

module Stack = {
  @react.component
  let make = (~children) => {
    <Components.Stack gap=#4> {children} </Components.Stack>
  }
}

module Row = {
  @react.component
  let make = (~children) => {
    <Components.Stack direction=#horizontal gap=#3 align=#center wrap=true>
      {children}
    </Components.Stack>
  }
}

module Grid = {
  @react.component
  let make = (~children) => {
    <div
      className={css({
        "display": "grid",
        "gridTemplateColumns": "repeat(auto-fit, minmax(320px, 1fr))",
        "gap": "1.5rem",
      })}>
      {children}
    </div>
  }
}

let formValue: ReactEvent.Form.t => string = %raw(`function(evt) { return evt.target.value }`)

module ActionsDemo = {
  @react.component
  let make = () => {
    <Grid>
      <DemoCard title="Variants">
        <Stack>
          <Components.Button variant=#primary> {React.string("Primary")} </Components.Button>
          <Components.Button variant=#secondary> {React.string("Secondary")} </Components.Button>
          <Components.Button variant=#outline> {React.string("Outline")} </Components.Button>
          <Components.Button variant=#ghost> {React.string("Ghost")} </Components.Button>
          <Components.Button variant=#danger> {React.string("Danger")} </Components.Button>
        </Stack>
      </DemoCard>
      <DemoCard title="Sizes and states">
        <Stack>
          <Row>
            <Components.Button size=#xs> {React.string("XS")} </Components.Button>
            <Components.Button size=#sm> {React.string("SM")} </Components.Button>
            <Components.Button size=#md> {React.string("MD")} </Components.Button>
            <Components.Button size=#lg> {React.string("LG")} </Components.Button>
          </Row>
          <Components.Button loading=true> {React.string("Saving")} </Components.Button>
          <Components.Button disabled=true> {React.string("Disabled")} </Components.Button>
          <Components.Button variant=#outline fullWidth=true>
            {React.string("Full width")}
          </Components.Button>
        </Stack>
      </DemoCard>
      <DemoCard title="Links and icon buttons">
        <Stack>
          <Row>
            <Components.Link href="/posts"> {React.string("Inline link")} </Components.Link>
            <Components.Link href="/about" variant=#nav> {React.string("Nav link")} </Components.Link>
            <Components.Link href="/journal" variant=#subtle>
              {React.string("Subtle link")}
            </Components.Link>
          </Row>
          <Row>
            <Components.IconButton label="New entry"> {React.string("＋")} </Components.IconButton>
            <Components.IconButton label="Catalog" variant=#ghost> {React.string("☰")} </Components.IconButton>
            <Components.IconButton label="Write" variant=#primary> {React.string("✎")} </Components.IconButton>
          </Row>
        </Stack>
      </DemoCard>
    </Grid>
  }
}

module FormsDemo = {
  @react.component
  let make = () => {
    let (inputValue, setInputValue) = React.useState(() => "")
    let (notes, setNotes) = React.useState(() => "")
    let (visibility, setVisibility) = React.useState(() => "private")
    let (allowComments, setAllowComments) = React.useState(() => true)

    <Grid>
      <DemoCard title="Input">
        <Stack>
          <Components.Input
            variant=#default
            placeholder="Default input"
            value={inputValue}
            onChange={evt => {
              let value = formValue(evt)
              setInputValue(_ => value)
            }}
          />
          <Components.Input variant=#filled placeholder="Filled input" />
          <Components.Input variant=#outlined placeholder="Outlined input" />
          <Components.Input variant=#flushed placeholder="Flushed input" />
          <Components.Input state=#error placeholder="Needs a title" />
          <Components.Input state=#success placeholder="Looks ready" />
        </Stack>
      </DemoCard>
      <DemoCard title="Textarea">
        <Components.Textarea
          placeholder="Write a margin note…"
          value={notes}
          ariaLabel="Margin notes"
          onChange={evt => {
            let value = formValue(evt)
            setNotes(_ => value)
          }}
        />
      </DemoCard>
      <DemoCard title="Select">
        <Components.Select
          ariaLabel="Visibility"
          value={visibility}
          onChange={evt => {
            let value = formValue(evt)
            setVisibility(_ => value)
          }}
          options={[
            {value: "private", label: "Private"},
            {value: "unlisted", label: "Unlisted"},
            {value: "public", label: "Public"},
          ]}
        />
      </DemoCard>
      <DemoCard title="Switch">
        <Stack>
          <Components.Switch
            checked={allowComments}
            label="Allow comments"
            onChange={next => setAllowComments(_ => next)}
          />
          <Components.Switch checked=false disabled=true label="Archived" />
        </Stack>
      </DemoCard>
      <DemoCard title="Form field">
        <Components.FormField
          label="Dek"
          htmlFor="dek-demo"
          hint="A short line under the title."
          required=true>
          <Components.Input id="dek-demo" placeholder="The architecture of silence" />
        </Components.FormField>
      </DemoCard>
    </Grid>
  }
}

module FeedbackDemo = {
  @react.component
  let make = () => {
    <Grid>
      <DemoCard title="Alert">
        <Stack>
          <Components.Alert variant=#info title="Desk">
            {React.string("Sign in to write in the journal.")}
          </Components.Alert>
          <Components.Alert variant=#success title="Saved">
            {React.string("The entry is on the desk.")}
          </Components.Alert>
          <Components.Alert variant=#warning title="Draft">
            {React.string("Title and body both need a little ink.")}
          </Components.Alert>
          <Components.Alert variant=#error title="Could not save">
            {React.string("The mock server did not accept the entry.")}
          </Components.Alert>
        </Stack>
      </DemoCard>
      <DemoCard title="Badge">
        <Row>
          <Components.Badge> {React.string("Default")} </Components.Badge>
          <Components.Badge variant=#primary> {React.string("ReScript")} </Components.Badge>
          <Components.Badge variant=#success> {React.string("Published")} </Components.Badge>
          <Components.Badge variant=#warning> {React.string("Draft")} </Components.Badge>
          <Components.Badge variant=#error> {React.string("Archived")} </Components.Badge>
        </Row>
      </DemoCard>
      <DemoCard title="Skeleton">
        <Stack>
          <Row>
            <Components.Skeleton variant=#circle />
            <div className={css({"flex": "1"})}>
              <Components.Skeleton variant=#title />
            </div>
          </Row>
          <Components.Skeleton.Stack count=3 />
          <Components.Skeleton variant=#block />
        </Stack>
      </DemoCard>
    </Grid>
  }
}

module EditorialDemo = {
  @react.component
  let make = () => {
    <Grid>
      <DemoCard title="Typography">
        <Stack>
          <Components.Typography.Display size=#lg>
            {React.string("Display Text")}
          </Components.Typography.Display>
          <Components.Typography.Heading level=#h2>
            {React.string("Heading Text")}
          </Components.Typography.Heading>
          <Components.Typography.Body>
            {React.string("Body text with line height for a long journal entry.")}
          </Components.Typography.Body>
          <Components.Typography.Caption>
            {React.string("Caption for dates and asides")}
          </Components.Typography.Caption>
          <Components.Typography.Overline>
            {React.string("Overline")}
          </Components.Typography.Overline>
        </Stack>
      </DemoCard>
      <DemoCard title="Avatar">
        <Row>
          <Components.Avatar name="Alice Chen" size=#sm />
          <Components.Avatar name="Bob Martinez" size=#md />
          <Components.Avatar name="Carol Davis" size=#lg />
        </Row>
      </DemoCard>
      <DemoCard title="Blockquote">
        <Components.Blockquote cite="Rich Hickey">
          {React.string("Simplicity is a prerequisite for reliability.")}
        </Components.Blockquote>
      </DemoCard>
      <DemoCard title="Chips">
        <Row>
          <Components.Chip> {React.string("#thoughts")} </Components.Chip>
          <Components.Chip active=true> {React.string("#design")} </Components.Chip>
          <Components.Chip> {React.string("#architecture")} </Components.Chip>
        </Row>
      </DemoCard>
      <DemoCard title="Card variants">
        <Stack>
          <Components.Card variant=#filled padding=#sm>
            <Components.Typography.Caption>
              {React.string("Filled")}
            </Components.Typography.Caption>
          </Components.Card>
          <Components.Card variant=#elevated padding=#sm>
            <Components.Typography.Caption>
              {React.string("Elevated")}
            </Components.Typography.Caption>
          </Components.Card>
          <Components.Card variant=#outlined padding=#sm>
            <Components.Typography.Caption>
              {React.string("Outlined")}
            </Components.Typography.Caption>
          </Components.Card>
        </Stack>
      </DemoCard>
    </Grid>
  }
}

module ReadingDemo = {
  @react.component
  let make = () => {
    <Grid>
      <DemoCard title="Article meta">
        <Components.ArticleMeta
          author="Alice Chen" date="Sunday, August 23, 2026" location="Studio"
        />
        <Components.Typography.Caption>
          {React.string("Author, date, and optional place in the reading pane.")}
        </Components.Typography.Caption>
      </DemoCard>
      <DemoCard title="Prose">
        <Components.Prose dropCap=true>
          <Components.Prose.Title> {React.string("The Architecture of Silence")} </Components.Prose.Title>
          <Components.Prose.Paragraph>
            {React.string("There is a specific quality to the quiet here in the early hours. It is not an absence of sound, but a presence of stillness.")}
          </Components.Prose.Paragraph>
          <Components.Prose.Paragraph>
            {React.string("The stepping stones force you to look down, which naturally clears the mind of broader anxieties.")}
          </Components.Prose.Paragraph>
        </Components.Prose>
      </DemoCard>
    </Grid>
  }
}

@react.component
let make = () => {
  let sectionStyles = css({
    "padding": "4rem 1rem 5rem",
    "maxWidth": "1100px",
    "margin": "0 auto",
  })

  <section className={sectionStyles}>
    <Components.Typography.Display size=#"3xl" align=#center>
      {React.string("Component Library")}
    </Components.Typography.Display>
    <Components.Typography.Body
      size=#lg
      align=#center
      className={css({"marginTop": "1rem", "color": Color.textSecondary})}>
      {React.string("The Journal kit: actions, forms, feedback, editorial type, and the reading pane.")}
    </Components.Typography.Body>
    <Components.Tabs
      className={css({"marginTop": "2.5rem"})}
      tabs={[
        {id: "actions", label: "Actions", content: <ActionsDemo />},
        {id: "forms", label: "Forms", content: <FormsDemo />},
        {id: "feedback", label: "Feedback", content: <FeedbackDemo />},
        {id: "editorial", label: "Editorial", content: <EditorialDemo />},
        {id: "reading", label: "Reading", content: <ReadingDemo />},
      ]}
    />
    <Components.Divider label="Reading type" />
    <Components.Typography.Caption align=#center>
      {React.string("IBM Plex for UI. Playfair Display for the journal itself.")}
    </Components.Typography.Caption>
  </section>
}
