import { createHash, timingSafeEqual } from "node:crypto";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { createSchema, createYoga } from "graphql-yoga";

const DEFAULT_CLIENT_ID = "the-journal";
const CODE_TTL_MS = 5 * 60 * 1000;
const TOKEN_TTL_SEC = 3600;

const demoUser = {
	id: "user-1",
	name: "Alice Chen",
	email: "alice@example.com",
	avatarUrl: null,
};

const users = [
	demoUser,
	{
		id: "user-2",
		name: "Bob Martinez",
		email: "bob@example.com",
		avatarUrl: null,
	},
];

const posts = [
	{
		id: "post-1",
		title: "Getting Started with ReScript",
		body: "ReScript is a robustly typed language that compiles to efficient and human-readable JavaScript. It comes with a lightning fast compiler toolchain that scales to any codebase size.\n\nThe type system stays out of the way until you need it, which makes it a good fit for a small journal as much as a large product. This desk uses that compiler, then lets React and Relay handle the rest of the page.",
		createdAt: "2026-04-10T10:00:00Z",
		authorId: "user-1",
	},
	{
		id: "post-2",
		title: "Building with Rspack",
		body: "Rspack is a high performance JavaScript bundler written in Rust. It offers strong compatibility with the webpack ecosystem while providing significantly better build performance.\n\nHot reload stays snappy even when the design system and Relay artifacts grow. For a writing desk, that means the editor can stay open while the GraphQL mock and the page update together.",
		createdAt: "2026-04-11T14:30:00Z",
		authorId: "user-2",
	},
	{
		id: "post-3",
		title: "Emotion CSS-in-JS Patterns",
		body: "Emotion is a performant and flexible CSS-in-JS library. It allows you to style applications with string or object styles and has a predictable composition model.\n\nThis journal uses Cosmonexus tokens through nova-emotion, so a theme toggle is just a data-theme attribute. The reading pane and the writing desk share those same surfaces and type sizes.",
		createdAt: "2026-04-12T09:15:00Z",
		authorId: "user-1",
	},
	{
		id: "post-4",
		title: "What the desk is for",
		body: "The catalog is for reading. The desk is for keeping. That split is the whole site: a public index of titles and synopses, a quiet page for the full entry, and a signed-in surface that does not pretend to be a feed.\n\nIf this journal later lives on a subdomain, the reading side can stay as it is. The desk does not need to travel with it.",
		createdAt: "2026-04-15T11:20:00Z",
		authorId: "user-2",
	},
	{
		id: "post-5",
		title: "Evening pages",
		body: "Some entries are only a few paragraphs because that is all the evening held. The type is large enough to slow the eye. The page is narrow enough that a sentence has to finish before another begins.\n\nThis is not a newsletter and not quite a diary. It is a place to put the sentences you want to find again.",
		createdAt: "2026-04-18T21:00:00Z",
		authorId: "user-1",
	},
];

let nextPostId = 6;

const typeDefs = readFileSync(
	join(dirname(fileURLToPath(import.meta.url)), "schema.graphql"),
	"utf-8",
);

const resolvers = {
	Query: {
		posts: () =>
			[...posts].sort((a, b) => (a.createdAt < b.createdAt ? 1 : -1)),
		post: (_, { id }) => posts.find((p) => p.id === id) || null,
		me: () => users[0],
	},
	Mutation: {
		createPost: (_, { title, body }) => {
			const post = {
				id: `post-${nextPostId++}`,
				title,
				body,
				createdAt: new Date().toISOString(),
				authorId: "user-1",
			};
			posts.unshift(post);
			return post;
		},
		updatePost: (_, { id, title, body }) => {
			const post = posts.find((p) => p.id === id);
			if (!post) {
				return null;
			}
			post.title = title;
			post.body = body;
			return post;
		},
	},
	Post: {
		author: (post) => users.find((u) => u.id === post.authorId),
	},
	Node: {
		__resolveType: (obj) => {
			if (obj.email) return "User";
			if (obj.title) return "Post";
			return null;
		},
	},
};

function extraOrigins() {
	return (process.env.ALLOWED_ORIGINS || "")
		.split(",")
		.map((value) => value.trim())
		.filter(Boolean);
}

function clientId() {
	return process.env.OAUTH_CLIENT_ID || DEFAULT_CLIENT_ID;
}

export function isAllowedOrigin(origin) {
	if (!origin) {
		return false;
	}
	if (
		origin === "http://localhost:8080" ||
		origin === "http://127.0.0.1:8080"
	) {
		return true;
	}
	if (extraOrigins().includes(origin)) {
		return true;
	}
	try {
		const url = new URL(origin);
		return url.protocol === "https:" && url.hostname.endsWith(".vercel.app");
	} catch {
		return false;
	}
}

export function isAllowedRedirect(redirectUri) {
	try {
		const url = new URL(redirectUri);
		return url.pathname === "/callback" && isAllowedOrigin(url.origin);
	} catch {
		return false;
	}
}

function requestOrigin(req) {
	const origin = req.headers.origin;
	return typeof origin === "string" ? origin : "";
}

function applyCors(req, res) {
	const origin = requestOrigin(req);
	if (isAllowedOrigin(origin)) {
		res.setHeader("Access-Control-Allow-Origin", origin);
		res.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
		res.setHeader(
			"Access-Control-Allow-Headers",
			"Content-Type, Authorization",
		);
	}
}

function sendJson(req, res, status, body) {
	applyCors(req, res);
	res.writeHead(status, { "Content-Type": "application/json" });
	res.end(JSON.stringify(body));
}

function encodePayload(payload) {
	return Buffer.from(JSON.stringify(payload), "utf8").toString("base64url");
}

function decodePayload(value) {
	try {
		return JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
	} catch {
		return null;
	}
}

function verifyPkce(verifier, challenge) {
	if (!verifier || !challenge) {
		return false;
	}
	const digest = createHash("sha256").update(verifier).digest("base64url");
	const left = Buffer.from(digest);
	const right = Buffer.from(challenge);
	return left.length === right.length && timingSafeEqual(left, right);
}

function readBody(req) {
	return new Promise((resolve, reject) => {
		let body = "";
		req.on("data", (chunk) => {
			body += chunk;
		});
		req.on("end", () => resolve(body));
		req.on("error", reject);
	});
}

function stripApiPrefix(req) {
	if (typeof req.url === "string" && req.url.startsWith("/api/")) {
		req.url = req.url.slice(4);
	} else if (req.url === "/api") {
		req.url = "/";
	}
}

const yoga = createYoga({
	schema: createSchema({ typeDefs, resolvers }),
	graphqlEndpoint: "/graphql",
	cors: {
		credentials: true,
	},
});

function handleAuthorize(req, res, url) {
	const redirectUri = url.searchParams.get("redirect_uri");
	const state = url.searchParams.get("state") || "";
	const requestedClientId = url.searchParams.get("client_id");
	const codeChallenge = url.searchParams.get("code_challenge");

	if (requestedClientId !== clientId()) {
		sendJson(req, res, 400, { error: "invalid_client" });
		return;
	}
	if (!codeChallenge) {
		sendJson(req, res, 400, { error: "invalid_request" });
		return;
	}
	if (!redirectUri || !isAllowedRedirect(redirectUri)) {
		sendJson(req, res, 400, { error: "invalid_redirect_uri" });
		return;
	}

	const code = encodePayload({
		exp: Date.now() + CODE_TTL_MS,
		clientId: requestedClientId,
		codeChallenge,
		redirectUri,
	});
	const callback = new URL(redirectUri);
	callback.searchParams.set("code", code);
	callback.searchParams.set("state", state);
	res.writeHead(302, { Location: callback.toString() });
	res.end();
}

async function handleToken(req, res) {
	const params = new URLSearchParams(await readBody(req));
	const payload = decodePayload(params.get("code") || "");

	if (
		!payload ||
		typeof payload.exp !== "number" ||
		payload.exp < Date.now() ||
		payload.clientId !== params.get("client_id") ||
		payload.redirectUri !== params.get("redirect_uri") ||
		!verifyPkce(params.get("code_verifier"), payload.codeChallenge)
	) {
		sendJson(req, res, 400, { error: "invalid_grant" });
		return;
	}

	sendJson(req, res, 200, {
		access_token: encodePayload({
			...demoUser,
			exp: Date.now() + TOKEN_TTL_SEC * 1000,
		}),
		token_type: "Bearer",
		expires_in: TOKEN_TTL_SEC,
	});
}

function handleUserInfo(req, res) {
	const header = req.headers.authorization || "";
	const token = header.startsWith("Bearer ") ? header.slice(7) : "";
	const payload = decodePayload(token);

	if (
		!payload ||
		typeof payload.exp !== "number" ||
		payload.exp < Date.now() ||
		typeof payload.id !== "string"
	) {
		sendJson(req, res, 401, { error: "invalid_token" });
		return;
	}

	sendJson(req, res, 200, {
		sub: payload.id,
		id: payload.id,
		name: payload.name,
		email: payload.email,
	});
}

export function handleRequest(req, res) {
	stripApiPrefix(req);
	const url = new URL(req.url, `http://${req.headers.host || "localhost"}`);

	if (url.pathname === "/oauth/authorize") {
		handleAuthorize(req, res, url);
		return;
	}

	if (url.pathname === "/oauth/token" && req.method === "OPTIONS") {
		applyCors(req, res);
		res.writeHead(204);
		res.end();
		return;
	}

	if (url.pathname === "/oauth/token" && req.method === "POST") {
		handleToken(req, res);
		return;
	}

	if (url.pathname === "/oauth/userinfo" && req.method === "OPTIONS") {
		applyCors(req, res);
		res.writeHead(204);
		res.end();
		return;
	}

	if (url.pathname === "/oauth/userinfo" && req.method === "GET") {
		handleUserInfo(req, res);
		return;
	}

	if (url.pathname === "/oauth/logout") {
		const postLogoutUri = url.searchParams.get("post_logout_redirect_uri");
		let location = "http://localhost:8080";
		if (postLogoutUri) {
			try {
				if (isAllowedOrigin(new URL(postLogoutUri).origin)) {
					location = postLogoutUri;
				}
			} catch {
				// Keep the local fallback when the URI is malformed.
			}
		}
		res.writeHead(302, { Location: location });
		res.end();
		return;
	}

	return yoga(req, res);
}
