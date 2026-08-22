import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Textarea } from "../components/Textarea/Textarea.bs.js";

describe("Textarea", () => {
	it("renders a textbox", () => {
		render(<Textarea.make ariaLabel="Entry body" />);
		expect(screen.getByRole("textbox")).toBeInTheDocument();
	});

	it("renders with a placeholder", () => {
		render(<Textarea.make placeholder="Write the entry…" />);
		expect(screen.getByPlaceholderText("Write the entry…")).toBeInTheDocument();
	});

	it("calls onChange when typing", () => {
		const handleChange = vi.fn();
		render(<Textarea.make onChange={handleChange} />);
		fireEvent.change(screen.getByRole("textbox"), {
			target: { value: "hello" },
		});
		expect(handleChange).toHaveBeenCalled();
	});

	it("renders with a controlled value", () => {
		render(<Textarea.make value="desk notes" />);
		expect(screen.getByRole("textbox")).toHaveValue("desk notes");
	});

	it("is disabled when disabled prop is true", () => {
		render(<Textarea.make disabled={true} />);
		expect(screen.getByRole("textbox")).toBeDisabled();
	});
});
