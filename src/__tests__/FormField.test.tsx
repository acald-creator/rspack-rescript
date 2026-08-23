import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { FormField } from "../components/FormField/FormField.bs.js";

describe("FormField", () => {
	it("associates a label with a control", () => {
		render(
			<FormField.make label="Title" htmlFor="entry-title">
				<input id="entry-title" />
			</FormField.make>,
		);
		expect(screen.getByLabelText("Title")).toBeInTheDocument();
	});

	it("renders helper text", () => {
		render(
			<FormField.make label="Dek" hint="A short line under the title.">
				<input />
			</FormField.make>,
		);
		expect(
			screen.getByText("A short line under the title."),
		).toBeInTheDocument();
	});

	it("renders an error alert", () => {
		render(
			<FormField.make label="Title" error="Needs a little ink.">
				<input />
			</FormField.make>,
		);
		expect(screen.getByRole("alert")).toHaveTextContent("Needs a little ink.");
	});
});
