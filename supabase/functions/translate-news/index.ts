import "jsr:@supabase/functions-js/edge-runtime.d.ts"

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
}

Deno.serve(async (req) => {

  // CORS

  if (req.method === "OPTIONS") {

    return new Response(
      "ok",
      {
        headers: corsHeaders,
      },
    )

  }

  try {

    const body = await req.json()

    const title = body.title
    const content = body.body

    if (!title || !content) {

      throw new Error("title または body が空です")

    }

    const openAiKey =
      Deno.env.get("OPENAI_API_KEY")

    if (!openAiKey) {

      throw new Error(
        "OPENAI_API_KEY が設定されていません"
      )

    }

    const prompt = `
以下の日本語ニュースを、
英語・繁体字中国語（台湾）・韓国語へ自然に翻訳してください。

JSONのみ返してください。

{
  "title_en": "",
  "body_en": "",
  "title_zh": "",
  "body_zh": "",
  "title_ko": "",
  "body_ko": ""
}

タイトル:
${title}

本文:
${content}
`

    const response = await fetch(
      "https://api.openai.com/v1/chat/completions",
      {

        method: "POST",

        headers: {
          "Content-Type": "application/json",
          "Authorization":
            `Bearer ${openAiKey}`,
        },

        body: JSON.stringify({

          model: "gpt-4o-mini",

          messages: [
            {
              role: "user",
              content: prompt,
            }
          ],

          temperature: 0.3,

          response_format: {
            type: "json_object",
          },

        }),

      }
    )

    if (!response.ok) {

      const errorData =
        await response.json()

      throw new Error(
        `OpenAI API Error: ${JSON.stringify(errorData)}`
      )

    }

    const data = await response.json()

    const text =
      data.choices?.[0]?.message?.content

    if (!text) {

      throw new Error(
        "OpenAI response が空です"
      )

    }

    return new Response(

      text,

      {
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },

    )

  } catch (e) {

    return new Response(

      JSON.stringify({

        error:
          e instanceof Error
            ? e.message
            : String(e),

      }),

      {
        status: 500,

        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },

    )

  }

})