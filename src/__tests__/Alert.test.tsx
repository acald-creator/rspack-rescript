import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Alert } from "../components/Alert/Alert.bs.js";

describe("Alert", () => {
	it("renders status role for success", () => {
		render(<Alert.make variant="success">Saved.</Alert.make>);
		expect(screen.getByRole("status")).toHaveTextContent("Saved.");
	});

	it("renders alert role for errors", () => {
		render(<Alert.make variant="error">Could not save.</Alert.make>);
		expect(screen.getByRole("alert")).toHaveTextContent("Could not save.");
	});

	it("renders an optional title", () => {
		render(
			<Alert.make variant="warning" title="Draft">
				Needs ink.
			</Alert.make>,
		);
		expect(screen.getByText("Draft")).toBeInTheDocument();
		expect(screen.getByText("Needs ink.")).toBeInTheDocument();
	});
});
