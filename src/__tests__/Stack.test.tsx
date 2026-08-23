import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Stack } from "../components/Stack/Stack.bs.js";

describe("Stack", () => {
	it("renders children", () => {
		render(
			<Stack.make>
				<span>One</span>
				<span>Two</span>
			</Stack.make>,
		);
		expect(screen.getByText("One")).toBeInTheDocument();
		expect(screen.getByText("Two")).toBeInTheDocument();
	});
});
