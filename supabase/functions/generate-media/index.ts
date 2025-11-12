import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

interface GenerateRequest {
  media_asset_id: string
  filter_id: string
  custom_prompt?: string
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // Create Supabase client with user's JWT
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      {
        global: {
          headers: { Authorization: req.headers.get('Authorization')! },
        },
      }
    )

    // Get user from JWT
    const {
      data: { user },
    } = await supabaseClient.auth.getUser()

    if (!user) {
      throw new Error('Unauthorized')
    }

    // Parse request body
    const { media_asset_id, filter_id, custom_prompt }: GenerateRequest = await req.json()

    // Get media asset
    const { data: mediaAsset, error: mediaError } = await supabaseClient
      .from('media_assets')
      .select('*')
      .eq('id', media_asset_id)
      .single()

    if (mediaError) throw mediaError

    // Get filter
    const { data: filter, error: filterError } = await supabaseClient
      .from('filters')
      .select('*')
      .eq('id', filter_id)
      .single()

    if (filterError) throw filterError

    // Get source media URL
    const { data: { publicUrl: sourceUrl } } = supabaseClient
      .storage
      .from('media-assets')
      .getPublicUrl(mediaAsset.storage_path)

    // Create initial generated_media record
    const { data: generatedMedia, error: createError } = await supabaseClient
      .from('generated_media')
      .insert({
        user_id: user.id,
        source_media_id: media_asset_id,
        filter_id: filter_id,
        custom_prompt: custom_prompt,
        result_storage_path: '', // Will be updated after generation
        result_type: filter.ai_provider === 'openai' ? 'video' : mediaAsset.file_type,
        ai_provider: filter.ai_provider,
        ai_model: filter.ai_model,
        status: 'processing',
      })
      .select()
      .single()

    if (createError) throw createError

    // Generate media based on AI provider
    let generatedUrl: string
    let generationMetadata: any = {}
    const startTime = Date.now()

    try {
      switch (filter.ai_provider) {
        case 'openai':
          generatedUrl = await generateWithOpenAI(sourceUrl, filter, custom_prompt)
          break
        case 'replicate':
          generatedUrl = await generateWithReplicate(sourceUrl, filter, custom_prompt)
          break
        case 'runway':
          generatedUrl = await generateWithRunway(sourceUrl, filter, custom_prompt)
          break
        case 'pika':
          generatedUrl = await generateWithPika(sourceUrl, filter, custom_prompt)
          break
        default:
          throw new Error(`Unsupported AI provider: ${filter.ai_provider}`)
      }

      const generationTime = Date.now() - startTime

      // Download generated media
      const generatedResponse = await fetch(generatedUrl)
      const generatedBlob = await generatedResponse.blob()

      // Upload to Supabase Storage
      const fileExtension = filter.ai_provider === 'openai' ? 'mp4' : mediaAsset.file_type === 'image' ? 'png' : 'mp4'
      const storagePath = `${user.id}/${generatedMedia.id}.${fileExtension}`

      const { error: uploadError } = await supabaseClient
        .storage
        .from('generated-media')
        .upload(storagePath, generatedBlob, {
          contentType: generatedResponse.headers.get('content-type') ?? 'video/mp4',
          cacheControl: '3600',
        })

      if (uploadError) throw uploadError

      // Update generated_media record with success
      const { error: updateError } = await supabaseClient
        .from('generated_media')
        .update({
          result_storage_path: storagePath,
          status: 'completed',
          generation_time: generationTime,
          ai_metadata: generationMetadata,
        })
        .eq('id', generatedMedia.id)

      if (updateError) throw updateError

      // Create remix record (tracks filter usage)
      await supabaseClient
        .from('remixes')
        .insert({
          user_id: user.id,
          filter_id: filter_id,
          generated_media_id: generatedMedia.id,
        })

      return new Response(
        JSON.stringify({
          success: true,
          generated_media_id: generatedMedia.id,
          storage_path: storagePath,
        }),
        {
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          status: 200,
        }
      )
    } catch (generationError) {
      // Update record with error
      await supabaseClient
        .from('generated_media')
        .update({
          status: 'failed',
          error_message: generationError.message,
        })
        .eq('id', generatedMedia.id)

      throw generationError
    }
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: error.message,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      }
    )
  }
})

// AI Provider Functions

async function generateWithOpenAI(
  sourceUrl: string,
  filter: any,
  customPrompt?: string
): Promise<string> {
  const apiKey = Deno.env.get('OPENAI_API_KEY')
  if (!apiKey) throw new Error('OpenAI API key not configured')

  // Note: OpenAI Sora is not yet publicly available
  // This is a placeholder for when the API becomes available
  // For now, we'll use DALL-E for image generation as a fallback

  const prompt = customPrompt || filter.prompt_template

  // Using DALL-E 3 for image generation (placeholder until Sora is available)
  const response = await fetch('https://api.openai.com/v1/images/generations', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: 'dall-e-3',
      prompt: `${prompt}. Style: meme, viral social media content`,
      n: 1,
      size: '1024x1024',
      quality: 'standard',
    }),
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`OpenAI API error: ${error}`)
  }

  const data = await response.json()
  return data.data[0].url
}

async function generateWithReplicate(
  sourceUrl: string,
  filter: any,
  customPrompt?: string
): Promise<string> {
  const apiKey = Deno.env.get('REPLICATE_API_KEY')
  if (!apiKey) throw new Error('Replicate API key not configured')

  const prompt = customPrompt || filter.prompt_template

  // Start prediction
  const startResponse = await fetch('https://api.replicate.com/v1/predictions', {
    method: 'POST',
    headers: {
      'Authorization': `Token ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      version: filter.ai_model,
      input: {
        image: sourceUrl,
        prompt: prompt,
        ...filter.settings,
      },
    }),
  })

  if (!startResponse.ok) {
    const error = await startResponse.text()
    throw new Error(`Replicate API error: ${error}`)
  }

  const prediction = await startResponse.json()

  // Poll for completion
  let result = prediction
  while (result.status === 'starting' || result.status === 'processing') {
    await new Promise(resolve => setTimeout(resolve, 1000))

    const pollResponse = await fetch(
      `https://api.replicate.com/v1/predictions/${prediction.id}`,
      {
        headers: {
          'Authorization': `Token ${apiKey}`,
        },
      }
    )

    result = await pollResponse.json()
  }

  if (result.status === 'failed') {
    throw new Error('Replicate generation failed')
  }

  return Array.isArray(result.output) ? result.output[0] : result.output
}

async function generateWithRunway(
  sourceUrl: string,
  filter: any,
  customPrompt?: string
): Promise<string> {
  const apiKey = Deno.env.get('RUNWAY_API_KEY')
  if (!apiKey) throw new Error('Runway API key not configured')

  // Runway ML Gen-2 API
  const prompt = customPrompt || filter.prompt_template

  const response = await fetch('https://api.runwayml.com/v1/gen2', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: filter.ai_model || 'gen2',
      image: sourceUrl,
      text_prompt: prompt,
      ...filter.settings,
    }),
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`Runway API error: ${error}`)
  }

  const data = await response.json()

  // Poll for completion
  let taskId = data.id
  let status = 'processing'
  let outputUrl = ''

  while (status === 'processing' || status === 'pending') {
    await new Promise(resolve => setTimeout(resolve, 2000))

    const statusResponse = await fetch(
      `https://api.runwayml.com/v1/tasks/${taskId}`,
      {
        headers: {
          'Authorization': `Bearer ${apiKey}`,
        },
      }
    )

    const statusData = await statusResponse.json()
    status = statusData.status
    outputUrl = statusData.output
  }

  if (status === 'failed') {
    throw new Error('Runway generation failed')
  }

  return outputUrl
}

async function generateWithPika(
  sourceUrl: string,
  filter: any,
  customPrompt?: string
): Promise<string> {
  const apiKey = Deno.env.get('PIKA_API_KEY')
  if (!apiKey) throw new Error('Pika API key not configured')

  const prompt = customPrompt || filter.prompt_template

  // Pika Labs API
  const response = await fetch('https://api.pika.art/v1/generate', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      image: sourceUrl,
      prompt: prompt,
      ...filter.settings,
    }),
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`Pika API error: ${error}`)
  }

  const data = await response.json()
  return data.video_url || data.output_url
}
