import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Select } from "../components/Select/Select.bs.js";

describe("Select", () => {
	const options = [
		{ value: "private", label: "Private" },
		{ value: "public", label: "Public" },
	];

	it("renders a combobox with choices", () => {
		render(<Select.make options={options} ariaLabel="Visibility" />);
		expect(screen.getByRole("combobox")).toBeInTheDocument();
		expect(screen.getByRole("option", { name: "Private" })).toBeInTheDocument();
	});

	it("renders with a controlled value", () => {
		render(
			<Select.make options={options} value="public" ariaLabel="Visibility" />,
		);
		expect(screen.getByRole("combobox")).toHaveValue("public");
	});

	it("calls onChange when the value changes", () => {
		const handleChange = vi.fn();
		render(
			<Select.make
				options={options}
				onChange={handleChange}
				ariaLabel="Visibility"
			/>,
		);
		fireEvent.change(screen.getByRole("combobox"), {
			target: { value: "public" },
		});
		expect(handleChange).toHaveBeenCalled();
	});
});
