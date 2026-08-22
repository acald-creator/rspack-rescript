import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Switch } from "../components/Switch/Switch.bs.js";

describe("Switch", () => {
	it("exposes a switch role", () => {
		render(<Switch.make ariaLabel="Allow comments" />);
		expect(screen.getByRole("switch")).toBeInTheDocument();
	});

	it("reflects the checked state", () => {
		render(<Switch.make checked={true} ariaLabel="Allow comments" />);
		expect(screen.getByRole("switch")).toHaveAttribute("aria-checked", "true");
	});

	it("calls onChange with the next value", () => {
		const handleChange = vi.fn();
		render(
			<Switch.make
				checked={false}
				onChange={handleChange}
				ariaLabel="Allow comments"
			/>,
		);
		fireEvent.click(screen.getByRole("switch"));
		expect(handleChange).toHaveBeenCalledWith(true);
	});

	it("does not toggle when disabled", () => {
		const handleChange = vi.fn();
		render(
			<Switch.make
				checked={false}
				disabled={true}
				onChange={handleChange}
				ariaLabel="Allow comments"
			/>,
		);
		fireEvent.click(screen.getByRole("switch"));
		expect(handleChange).not.toHaveBeenCalled();
	});
});
