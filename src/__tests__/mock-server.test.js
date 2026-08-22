/** @vitest-environment node */

import { createHash } from "node:crypto";
import { createServer } from "node:http";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import {
	handleRequest,
	isAllowedOrigin,
	isAllowedRedirect,
} from "../../mock-server/handler.mjs";

const verifier = "demo-code-verifier-value-for-pkce-tests";
const challenge = createHash("sha256").update(verifier).digest("base64url");

const listen = () =>
	new Promise((resolve) => {
		const server = createServer(handleRequest);
		server.listen(0, "127.0.0.1", () => {
			const { port } = server.address();
			resolve({ server, port });
		});
	});

describe("mock OAuth allowlist", () => {
	it("allows local and Vercel preview origins", () => {
		expect(isAllowedOrigin("http://localhost:8080")).toBe(true);
		expect(isAllowedOrigin("https://rspack-rescript-git-main.vercel.app")).toBe(
			true,
		);
		expect(isAllowedOrigin("https://evil.example")).toBe(false);
	});

	it("only allows /callback on an allowed origin", () => {
		expect(isAllowedRedirect("http://localhost:8080/callback")).toBe(true);
		expect(isAllowedRedirect("http://localhost:8080/login")).toBe(false);
		expect(isAllowedRedirect("https://evil.example/callback")).toBe(false);
	});
});

describe("mock OAuth + GraphQL server", () => {
	let server;
	let port;

	beforeAll(async () => {
		({ server, port } = await listen());
	});

	afterAll(
		() =>
			new Promise((resolve, reject) => {
				server.close((error) => (error ? reject(error) : resolve()));
			}),
	);

	it("completes authorize, token, and userinfo", async () => {
		const authorize = new URL(`http://127.0.0.1:${port}/oauth/authorize`);
		authorize.searchParams.set("client_id", "rspack-rescript-template");
		authorize.searchParams.set(
			"redirect_uri",
			"http://localhost:8080/callback",
		);
		authorize.searchParams.set("state", "demo-state");
		authorize.searchParams.set("code_challenge", challenge);
		authorize.searchParams.set("code_challenge_method", "S256");

		const authorizeResponse = await fetch(authorize, { redirect: "manual" });
		expect(authorizeResponse.status).toBe(302);
		const callback = new URL(authorizeResponse.headers.get("location"));
		expect(callback.origin).toBe("http://localhost:8080");
		const code = callback.searchParams.get("code");
		expect(code).toBeTruthy();

		const tokenResponse = await fetch(`http://127.0.0.1:${port}/oauth/token`, {
			method: "POST",
			headers: {
				"content-type": "application/x-www-form-urlencoded",
				origin: "http://localhost:8080",
			},
			body: new URLSearchParams({
				grant_type: "authorization_code",
				client_id: "rspack-rescript-template",
				code,
				redirect_uri: "http://localhost:8080/callback",
				code_verifier: verifier,
			}),
		});
		expect(tokenResponse.status).toBe(200);
		const token = await tokenResponse.json();
		expect(token.token_type).toBe("Bearer");
		expect(token.access_token).toBeTruthy();

		const userInfoResponse = await fetch(
			`http://127.0.0.1:${port}/oauth/userinfo`,
			{
				headers: {
					authorization: `Bearer ${token.access_token}`,
					origin: "http://localhost:8080",
				},
			},
		);
		expect(userInfoResponse.status).toBe(200);
		await expect(userInfoResponse.json()).resolves.toMatchObject({
			id: "user-1",
			name: "Alice Chen",
			email: "alice@example.com",
		});
	});

	it("rejects an open redirect", async () => {
		const authorize = new URL(`http://127.0.0.1:${port}/oauth/authorize`);
		authorize.searchParams.set("client_id", "rspack-rescript-template");
		authorize.searchParams.set("redirect_uri", "https://evil.example/callback");
		authorize.searchParams.set("state", "demo-state");
		authorize.searchParams.set("code_challenge", challenge);

		const response = await fetch(authorize, { redirect: "manual" });
		expect(response.status).toBe(400);
	});

	it("creates and updates a post", async () => {
		const createResponse = await fetch(`http://127.0.0.1:${port}/graphql`, {
			method: "POST",
			headers: {
				"content-type": "application/json",
				origin: "http://localhost:8080",
			},
			body: JSON.stringify({
				query: `
          mutation {
            createPost(title: "Desk notes", body: "Written from the journal.") {
              id
              title
              body
            }
          }
        `,
			}),
		});
		expect(createResponse.status).toBe(200);
		const created = await createResponse.json();
		const id = created.data.createPost.id;
		expect(created.data.createPost.title).toBe("Desk notes");

		const updateResponse = await fetch(`http://127.0.0.1:${port}/graphql`, {
			method: "POST",
			headers: {
				"content-type": "application/json",
				origin: "http://localhost:8080",
			},
			body: JSON.stringify({
				query: `
          mutation ($id: ID!) {
            updatePost(id: $id, title: "Desk notes, revised", body: "Edited on the desk.") {
              id
              title
              body
            }
          }
        `,
				variables: { id },
			}),
		});
		expect(updateResponse.status).toBe(200);
		const updated = await updateResponse.json();
		expect(updated.data.updatePost).toMatchObject({
			id,
			title: "Desk notes, revised",
			body: "Edited on the desk.",
		});
	});

	it("serves GraphQL posts", async () => {
		const response = await fetch(`http://127.0.0.1:${port}/graphql`, {
			method: "POST",
			headers: {
				"content-type": "application/json",
				origin: "http://localhost:8080",
			},
			body: JSON.stringify({ query: "{ posts { id title } }" }),
		});
		expect(response.status).toBe(200);
		const json = await response.json();
		expect(json.data.posts.length).toBeGreaterThan(0);
	});
});
