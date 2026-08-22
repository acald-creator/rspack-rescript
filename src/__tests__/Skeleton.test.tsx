import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Skeleton } from "../components/Skeleton/Skeleton.bs.js";

describe("Skeleton", () => {
	it("renders a hidden placeholder", () => {
		const { container } = render(<Skeleton.make />);
		expect(container.firstChild).toHaveAttribute("aria-hidden", "true");
	});
});
