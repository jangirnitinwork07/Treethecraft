import asyncio
import os
import random
from datetime import datetime, timezone
from motor.motor_asyncio import AsyncIOMotorClient
from dotenv import load_dotenv

try:
    from PIL import Image, ImageDraw
except ImportError:
    print("Installing Pillow...")
    os.system("pip install pillow")
    from PIL import Image, ImageDraw

load_dotenv()

MONGO_URI = os.getenv("MONGO_URI", "mongodb+srv://nkjrajotiya303712_db_user:3GR5gjScBDNcNRmk@treethecraft1.mgmgzqk.mongodb.net/")
DB_NAME = os.getenv("DB_NAME", "treethecraft")
UPLOAD_DIR = "uploads"

os.makedirs(UPLOAD_DIR, exist_ok=True)

TITLES = [
    "Whispering Pines at Dawn", "Monsoon Over Hooghly", "Golden Banyan",
    "Serenity in Terracotta", "Autumn Mist in Darjeeling", "Sacred Lotus Pond",
    "Solitude by the Lake", "Echoes of Banaras", "Crimson Sunset",
    "The Old Courtyard", "Blooming Gulmohar", "Silent Valley",
    "Reflections in Rain", "Rustic Village Morning", "Mystic Mountains",
    "Dancing Bamboo", "Amber Horizon", "Still Life with Clay Pots",
    "Twilight Over Ganga", "Forest Canopy", "Desert Mirage",
    "Winds of Santiniketan", "Emerald Meadow", "Cobalt Dreams",
    "The Weaver's Loom", "Misty Tea Gardens", "Golden Harvest",
    "Moonlit Riverbank", "Blossom Trail", "Earth & Sky"
]

MEDIUMS = ["Oil", "Acrylic", "Watercolor", "Mixed media"]
SIZES = ["18 x 24 inches", "24 x 36 inches", "16 x 20 inches", "30 x 40 inches", "12 x 16 inches"]

PALETTES = [
    [(217, 119, 87), (244, 238, 224), (74, 103, 65), (44, 44, 44)],   # Terracotta & Sage
    [(43, 76, 126), (220, 198, 160), (192, 96, 68), (245, 242, 235)], # Cobalt & Ochre
    [(85, 113, 83), (230, 220, 198), (169, 132, 103), (58, 50, 46)],  # Forest & Clay
    [(180, 101, 74), (235, 217, 180), (107, 142, 128), (38, 38, 38)], # Warm Earth
]

def create_artistic_image(filepath, seed_num):
    random.seed(seed_num)
    palette = random.choice(PALETTES)
    width, height = 800, 1000
    img = Image.new("RGB", (width, height), palette[1])
    draw = ImageDraw.Draw(img)

    # Abstract geometric & organic shapes (gallery art style)
    for _ in range(12):
        color = random.choice(palette)
        x1 = random.randint(-100, width - 100)
        y1 = random.randint(-100, height - 100)
        x2 = x1 + random.randint(150, 500)
        y2 = y1 + random.randint(150, 600)
        if random.choice([True, False]):
            draw.ellipse([x1, y1, x2, y2], fill=color)
        else:
            draw.rectangle([x1, y1, x2, y2], fill=color)

    # Frame border effect
    draw.rectangle([20, 20, width - 20, height - 20], outline=palette[3], width=4)
    img.save(filepath, "JPEG", quality=88)

async def seed():
    client = AsyncIOMotorClient(MONGO_URI)
    db = client[DB_NAME]
    
    # Purane dummy records clean karein taaki validation error na aaye
    await db.paintings.delete_many({"image_url": {"$regex": "^/uploads/dummy_art_"}})
    
    paintings = []
    print("Generating 30 local artwork images & inserting into MongoDB...")

    for i in range(1, 31):
        filename = f"dummy_art_{i}.jpg"
        filepath = os.path.join(UPLOAD_DIR, filename)
        
        if not os.path.exists(filepath):
            create_artistic_image(filepath, i)

        is_sold = (i % 6 == 0)
        medium = MEDIUMS[i % len(MEDIUMS)]
        now = datetime.now(timezone.utc)
        
        painting_doc = {
            "title": TITLES[i - 1],
            "category": medium.lower().replace(" ", "_"),
            "medium": medium,
            "dimensions": random.choice(SIZES),
            "price": random.choice([4500, 6000, 8500, 12000, 15000, 22000]),
            "description": f"An original {medium.lower()} painting capturing natural textures, light, and organic warmth. Hand-painted on archival canvas.",
            "image_url": f"/uploads/{filename}",
            "is_sold": is_sold,
            "status": "sold" if is_sold else "available",
            "created_at": now,
            "updated_at": now
        }
        paintings.append(painting_doc)

    await db.paintings.insert_many(paintings)
    print("✅ Successfully seeded 30 paintings with category and updated_at!")
    client.close()


if __name__ == "__main__":
    asyncio.run(seed())
