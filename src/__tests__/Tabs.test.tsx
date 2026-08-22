import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Tabs } from "../components/Tabs/Tabs.bs.js";

describe("Tabs", () => {
	const tabs = [
		{ id: "actions", label: "Actions", content: "Button variants" },
		{ id: "forms", label: "Forms", content: "Input fields" },
	];

	it("shows the first panel by default", () => {
		render(<Tabs.make tabs={tabs} />);
		expect(screen.getByRole("tabpanel")).toHaveTextContent("Button variants");
	});

	it("switches panels on click", () => {
		render(<Tabs.make tabs={tabs} />);
		fireEvent.click(screen.getByRole("tab", { name: "Forms" }));
		expect(screen.getByRole("tabpanel")).toHaveTextContent("Input fields");
	});

	it("marks the active tab as selected", () => {
		render(<Tabs.make tabs={tabs} />);
		expect(screen.getByRole("tab", { name: "Actions" })).toHaveAttribute(
			"aria-selected",
			"true",
		);
		expect(screen.getByRole("tab", { name: "Forms" })).toHaveAttribute(
			"aria-selected",
			"false",
		);
	});
});
