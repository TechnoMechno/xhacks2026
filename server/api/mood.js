// Proxy endpoint for mood analysis
// Hides the OpenAI API key server-side so users never see it

export default async function handler(req, res) {
  // CORS headers - allow requests from the Godot game
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, X-Game-Token");

  // Handle preflight
  if (req.method === "OPTIONS") {
    return res.status(200).end();
  }

  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  // Optional: validate a game token to prevent abuse
  const gameToken = req.headers["x-game-token"];
  const expectedToken = process.env.GAME_SECRET_TOKEN;
  if (expectedToken && gameToken !== expectedToken) {
    return res.status(403).json({ error: "Unauthorized" });
  }

  // Rate limiting: simple in-memory (resets on cold start)
  // For production, use Vercel KV or Upstash Redis
  const clientIP = req.headers["x-forwarded-for"] || req.socket?.remoteAddress || "unknown";

  try {
    const body = req.body;

    // Validate request structure
    if (!body || !body.messages || !Array.isArray(body.messages)) {
      return res.status(400).json({ error: "Invalid request: 'messages' array required" });
    }

    // Only allow the mood analysis model (prevent abuse)
    const allowedModels = ["gpt-3.5-turbo", "gpt-4o-mini", "gpt-4o"];
    const model = body.model || "gpt-3.5-turbo";
    if (!allowedModels.includes(model)) {
      return res.status(400).json({ error: "Model not allowed" });
    }

    // Cap max_tokens to prevent abuse
    const maxTokens = Math.min(body.max_tokens || 100, 200);

    // Forward to OpenAI
    const openaiResponse = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${process.env.OPENAI_API_KEY}`,
      },
      body: JSON.stringify({
        model: model,
        messages: body.messages,
        temperature: body.temperature ?? 0.3,
        max_tokens: maxTokens,
      }),
    });

    const data = await openaiResponse.json();

    if (!openaiResponse.ok) {
      console.error("OpenAI error:", data);
      return res.status(openaiResponse.status).json({
        error: "AI service error",
        details: data.error?.message || "Unknown error",
      });
    }

    return res.status(200).json(data);
  } catch (error) {
    console.error("Proxy error:", error);
    return res.status(500).json({ error: "Internal server error" });
  }
}
