
import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

type WeatherRequest = {
  action?: unknown;
  city?: unknown;
  query?: unknown;
  lat?: unknown;
  lon?: unknown;
  limit?: unknown;
};

function jsonResponse(
  status: number,
  payload: Record<string, unknown>,
): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: corsHeaders,
  });
}

function validCoordinatePair(
  body: WeatherRequest,
): body is WeatherRequest & { lat: number; lon: number } {
  return typeof body.lat === "number" &&
    Number.isFinite(body.lat) &&
    body.lat >= -90 &&
    body.lat <= 90 &&
    typeof body.lon === "number" &&
    Number.isFinite(body.lon) &&
    body.lon >= -180 &&
    body.lon <= 180;
}

function getCity(body: WeatherRequest): string | null {
  if (typeof body.city !== "string") return null;
  const city = body.city.trim();
  return city.length > 0 && city.length <= 120 ? city : null;
}

function getSearchQuery(body: WeatherRequest): string | null {
  if (typeof body.query !== "string") return null;
  const query = body.query.trim();
  return query.length >= 2 && query.length <= 120 ? query : null;
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse(405, { error: "Use POST for weather requests." });
  }

  let body: WeatherRequest;
  try {
    const payload: unknown = await request.json();
    if (typeof payload !== "object" || payload === null || Array.isArray(payload)) {
      return jsonResponse(400, { error: "Request body must be a JSON object." });
    }
    body = payload as WeatherRequest;
  } catch {
    return jsonResponse(400, { error: "Request body must be valid JSON." });
  }


  const apiKey = Deno.env.get("OPENWEATHER_API_KEY");
  if (!apiKey) {
    console.error("OPENWEATHER_API_KEY secret is not configured.");
    return jsonResponse(500, {
      error: "Weather service is not configured. Please try again later.",
    });
  }

  const parameters = new URLSearchParams({ appid: apiKey, units: "metric" });
  let path: string;
  const action = body.action;
  let responseShape: "weather" | "list" | "reverse" = "weather";

  if (action === "current") {
    const city = getCity(body);
    if (city) {
      parameters.set("q", city);
    } else if (validCoordinatePair(body)) {
      parameters.set("lat", String(body.lat));
      parameters.set("lon", String(body.lon));
    } else {
      return jsonResponse(400, {
        error: "Provide a city name or valid latitude and longitude.",
      });
    }
    path = "/data/2.5/weather";
  } else if (action === "forecast") {
    if (!validCoordinatePair(body)) {
      return jsonResponse(400, {
        error: "Provide valid latitude and longitude for the forecast.",
      });
    }
    parameters.set("lat", String(body.lat));
    parameters.set("lon", String(body.lon));
    path = "/data/2.5/forecast";
  } else if (action === "geocode") {
    const query = getSearchQuery(body);
    if (!query) {
      return jsonResponse(400, {
        error: "Enter a city name with at least two characters.",
      });
    }
    const requestedLimit = typeof body.limit === "number" ? body.limit : 6;
    const limit = Number.isInteger(requestedLimit)
      ? Math.min(Math.max(requestedLimit, 1), 6)
      : 6;
    parameters.set("q", query);
    parameters.set("limit", String(limit));
    path = "/geo/1.0/direct";
    responseShape = "list";
  } else if (action === "reverse-geocode") {
    if (!validCoordinatePair(body)) {
      return jsonResponse(400, {
        error: "Provide valid latitude and longitude for reverse geocoding.",
      });
    }
    parameters.set("lat", String(body.lat));
    parameters.set("lon", String(body.lon));
    parameters.set("limit", "1");
    path = "/geo/1.0/reverse";
    responseShape = "reverse";
  } else {
    return jsonResponse(400, {
      error:
        "Unsupported action. Use current, forecast, geocode, or reverse-geocode.",
    });
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 12000);
  try {
    const upstream = await fetch(
      `https://api.openweathermap.org${path}?${parameters.toString()}`,
      { signal: controller.signal },
    );
    const payload: unknown = await upstream.json();

    if (!upstream.ok) {
      const upstreamMessage =
        typeof payload === "object" && payload !== null &&
          "message" in payload && typeof payload.message === "string"
          ? payload.message
          : "";
      if (upstream.status === 404) {
        return jsonResponse(404, { error: "City not found." });
      }
      if (upstream.status === 429) {
        return jsonResponse(429, {
          error: "Weather service request limit reached. Try again shortly.",
        });
      }
      if (upstream.status === 401) {
        console.error("OpenWeatherMap rejected the configured API key.");
        return jsonResponse(502, {
          error: "Weather service is temporarily unavailable.",
        });
      }
      console.error(
        `OpenWeatherMap returned ${upstream.status}: ${upstreamMessage}`,
      );
      const status = upstream.status >= 500 ? 502 : upstream.status;
      return jsonResponse(status, {
        error: "Weather service could not complete the request.",
      });
    }

    if (responseShape === "list") {
      if (!Array.isArray(payload)) {
        return jsonResponse(502, {
          error: "Weather service returned an unexpected response.",
        });
      }
      return jsonResponse(200, { results: payload });
    }
    if (responseShape === "reverse") {
      if (!Array.isArray(payload)) {
        return jsonResponse(502, {
          error: "Weather service returned an unexpected response.",
        });
      }
      return jsonResponse(200, { result: payload[0] ?? null });
    }
    if (typeof payload !== "object" || payload === null) {
      return jsonResponse(502, {
        error: "Weather service returned an unexpected response.",
      });
    }
    return jsonResponse(200, payload as Record<string, unknown>);
  } catch (error) {
    if (error instanceof Error && error.name === "AbortError") {
      return jsonResponse(504, {
        error: "Weather service timed out. Please retry.",
      });
    }
    console.error("Weather gateway request failed.", error);
    return jsonResponse(502, {
      error: "Unable to reach the weather service.",
    });
  } finally {
    clearTimeout(timeout);
  }
});
