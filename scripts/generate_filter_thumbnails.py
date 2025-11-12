#!/usr/bin/env python3
"""
Generate Professional Filter Thumbnails using OpenAI DALL-E 3
Creates high-quality thumbnail images for each filter in Mimely
"""

import os
import requests
import json
from pathlib import Path

# OpenAI API Key from supabase functions .env
OPENAI_API_KEY = os.environ.get('OPENAI_API_KEY')
if not OPENAI_API_KEY:
    raise ValueError("OPENAI_API_KEY environment variable is required")

# Filter definitions with thumbnail prompts
FILTERS = [
    {
        "id": "filter-001",
        "name": "Epic Movie Poster",
        "prompt": "Create a dramatic movie poster thumbnail featuring a silhouette of a person with epic cinematic lighting, bold typography showing 'EPIC', high contrast, professional color grading, theatrical atmosphere, Hollywood blockbuster style, 1:1 square format"
    },
    {
        "id": "filter-002",
        "name": "Anime Character",
        "prompt": "Create a beautiful anime character thumbnail with large expressive eyes, vibrant pink and blue hair, dynamic pose, cel-shaded style, manga-inspired aesthetics, Studio Ghibli meets modern anime quality, 1:1 square format"
    },
    {
        "id": "filter-003",
        "name": "Retro 80s Vibe",
        "prompt": "Create a retro 80s aesthetic thumbnail with neon pink and blue colors, VHS glitch effects, vaporwave style grid, synthwave sunset, geometric patterns, nostalgic vintage vibes, 1:1 square format"
    },
    {
        "id": "filter-004",
        "name": "Renaissance Painting",
        "prompt": "Create a Renaissance painting thumbnail showing a classical portrait composition, oil painting texture, dramatic chiaroscuro lighting, golden age artistry, museum-quality detail, style of Raphael, 1:1 square format"
    },
    {
        "id": "filter-005",
        "name": "Cyberpunk Future",
        "prompt": "Create a cyberpunk aesthetic thumbnail with neon purple and cyan lighting, futuristic technology, urban dystopia, holographic effects, high-tech atmosphere, Blade Runner style, 1:1 square format"
    },
    {
        "id": "filter-006",
        "name": "Pixar Character",
        "prompt": "Create a Pixar-style 3D character thumbnail with exaggerated cute features, glossy textures, vibrant colors, adorable proportions, signature Pixar charm, animated movie quality, 1:1 square format"
    },
    {
        "id": "filter-007",
        "name": "Street Art Graffiti",
        "prompt": "Create a vibrant street art graffiti thumbnail with spray paint textures, bold outlines, urban aesthetics, Banksy-inspired style, colorful characters, contemporary street culture, 1:1 square format"
    },
    {
        "id": "filter-008",
        "name": "Dreamy Watercolor",
        "prompt": "Create a soft watercolor painting thumbnail with flowing pastel colors, gentle brush strokes, dreamy atmosphere, artistic paper texture, ethereal and peaceful aesthetic, 1:1 square format"
    },
    {
        "id": "filter-009",
        "name": "Comic Book Hero",
        "prompt": "Create a comic book superhero thumbnail with bold outlines, halftone dots, dynamic action pose, classic Marvel/DC comic art style, POW effect, vibrant primary colors, 1:1 square format"
    },
    {
        "id": "filter-010",
        "name": "Vintage Polaroid",
        "prompt": "Create a vintage Polaroid photo thumbnail with faded warm colors, film grain, soft focus, instant camera aesthetics, nostalgic 70s vibe, white polaroid frame, 1:1 square format"
    }
]

def generate_image(prompt, filename):
    """Generate an image using DALL-E 3"""
    print(f"🎨 Generating: {filename}")
    print(f"   Prompt: {prompt[:80]}...")

    headers = {
        "Authorization": f"Bearer {OPENAI_API_KEY}",
        "Content-Type": "application/json"
    }

    data = {
        "model": "dall-e-3",
        "prompt": prompt,
        "n": 1,
        "size": "1024x1024",
        "quality": "hd",
        "style": "vivid"
    }

    try:
        response = requests.post(
            "https://api.openai.com/v1/images/generations",
            headers=headers,
            json=data,
            timeout=60
        )
        response.raise_for_status()

        result = response.json()
        image_url = result['data'][0]['url']

        # Download the image
        print(f"   📥 Downloading from: {image_url[:50]}...")
        img_response = requests.get(image_url, timeout=30)
        img_response.raise_for_status()

        # Save the image
        output_dir = Path("generated_thumbnails")
        output_dir.mkdir(exist_ok=True)

        output_path = output_dir / filename
        with open(output_path, 'wb') as f:
            f.write(img_response.content)

        print(f"   ✅ Saved: {output_path}")
        print(f"   🔗 URL: {image_url}")
        print()

        return image_url

    except requests.exceptions.RequestException as e:
        print(f"   ❌ Error: {e}")
        print()
        return None

def main():
    """Main function to generate all filter thumbnails"""
    print("=" * 80)
    print("🎭 Mimely Filter Thumbnail Generator")
    print("=" * 80)
    print()
    print(f"📊 Generating {len(FILTERS)} professional thumbnails using DALL-E 3")
    print()

    results = []

    for filter_data in FILTERS:
        filter_id = filter_data["id"]
        filter_name = filter_data["name"]
        prompt = filter_data["prompt"]
        filename = f"{filter_id}-thumbnail.png"

        print(f"{'=' * 80}")
        print(f"🎨 Filter: {filter_name} ({filter_id})")
        print(f"{'=' * 80}")

        image_url = generate_image(prompt, filename)

        results.append({
            "filter_id": filter_id,
            "name": filter_name,
            "image_url": image_url,
            "filename": filename
        })

        # Be nice to the API
        import time
        time.sleep(2)

    # Save results to JSON
    output_file = Path("generated_thumbnails") / "results.json"
    with open(output_file, 'w') as f:
        json.dump(results, f, indent=2)

    print("=" * 80)
    print("✅ All thumbnails generated!")
    print(f"📁 Output directory: generated_thumbnails/")
    print(f"📄 Results saved to: {output_file}")
    print("=" * 80)
    print()
    print("📋 Summary:")
    successful = sum(1 for r in results if r['image_url'])
    print(f"   ✅ Successful: {successful}/{len(FILTERS)}")
    print(f"   ❌ Failed: {len(FILTERS) - successful}/{len(FILTERS)}")
    print()
    print("🚀 Next steps:")
    print("   1. Upload images to Supabase Storage")
    print("   2. Update filter records with new thumbnail URLs")
    print("   3. Run the demo data SQL script")
    print()

if __name__ == "__main__":
    main()
