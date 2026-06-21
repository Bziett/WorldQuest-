import json
from pathlib import Path


THEMES = [
    ("greetings", "Greetings", "social", ["hello", "goodbye", "thanks", "please", "sorry", "morning", "evening", "welcome", "friend", "name", "meet", "smile"]),
    ("family", "Family", "home", ["mother", "father", "sister", "brother", "parent", "child", "baby", "grandma", "grandpa", "cousin", "uncle", "aunt"]),
    ("school", "School", "study", ["teacher", "student", "class", "lesson", "book", "pen", "pencil", "desk", "board", "homework", "exam", "library"]),
    ("colors_shapes", "Colors & Shapes", "visual", ["red", "blue", "green", "yellow", "black", "white", "circle", "square", "triangle", "line", "star", "bright"]),
    ("numbers_time", "Numbers & Time", "time", ["one", "two", "three", "first", "second", "hour", "minute", "today", "tomorrow", "yesterday", "early", "late"]),
    ("food_drinks", "Food & Drinks", "food", ["rice", "bread", "egg", "meat", "fish", "soup", "fruit", "apple", "banana", "water", "milk", "juice"]),
    ("animals", "Animals", "nature", ["cat", "dog", "bird", "fish", "horse", "cow", "duck", "lion", "tiger", "monkey", "rabbit", "elephant"]),
    ("body_health", "Body & Health", "health", ["head", "hand", "foot", "eye", "ear", "mouth", "heart", "doctor", "nurse", "medicine", "healthy", "tired"]),
    ("home_rooms", "Home & Rooms", "home", ["house", "room", "kitchen", "bedroom", "bathroom", "door", "window", "table", "chair", "bed", "lamp", "garden"]),
    ("clothes", "Clothes", "style", ["shirt", "pants", "dress", "skirt", "shoes", "socks", "hat", "coat", "jacket", "uniform", "pocket", "button"]),
    ("weather", "Weather", "nature", ["sunny", "rainy", "cloudy", "windy", "storm", "snow", "hot", "cold", "warm", "cool", "umbrella", "forecast"]),
    ("daily_routines", "Daily Routines", "life", ["wake", "brush", "wash", "eat", "drink", "study", "work", "sleep", "cook", "clean", "walk", "rest"]),
    ("sports", "Sports", "sport", ["soccer", "basketball", "tennis", "swim", "run", "jump", "team", "coach", "score", "match", "winner", "practice"]),
    ("transport", "Transport", "travel", ["car", "bus", "train", "bike", "plane", "boat", "taxi", "station", "ticket", "road", "airport", "driver"]),
    ("city_places", "City Places", "city", ["city", "street", "park", "market", "bank", "hotel", "museum", "hospital", "school", "cinema", "restaurant", "office"]),
    ("travel", "Travel", "travel", ["trip", "map", "passport", "hotel", "beach", "mountain", "tour", "camera", "luggage", "guide", "arrive", "depart"]),
    ("shopping", "Shopping", "shop", ["shop", "store", "price", "money", "cheap", "expensive", "cash", "card", "receipt", "sale", "buy", "sell"]),
    ("technology", "Technology", "tech", ["computer", "screen", "keyboard", "mouse", "phone", "tablet", "camera", "printer", "battery", "charger", "internet", "password"]),
    ("internet_media", "Internet & Media", "media", ["website", "email", "message", "video", "photo", "music", "search", "download", "upload", "online", "channel", "comment"]),
    ("work_jobs", "Work & Jobs", "work", ["job", "worker", "manager", "meeting", "project", "report", "office", "email", "task", "deadline", "salary", "interview"]),
    ("nature", "Nature", "nature", ["tree", "flower", "river", "lake", "forest", "mountain", "ocean", "island", "field", "leaf", "grass", "stone"]),
    ("emotions", "Emotions", "social", ["happy", "sad", "angry", "afraid", "excited", "bored", "calm", "proud", "shy", "lonely", "surprised", "worried"]),
    ("hobbies", "Hobbies", "life", ["read", "draw", "paint", "dance", "sing", "cook", "garden", "collect", "play", "travel", "watch", "listen"]),
    ("music_arts", "Music & Arts", "art", ["song", "music", "piano", "guitar", "drum", "voice", "artist", "paint", "color", "stage", "dance", "museum"]),
    ("science", "Science", "study", ["science", "energy", "light", "sound", "plant", "animal", "water", "earth", "space", "planet", "experiment", "lab"]),
    ("environment", "Environment", "nature", ["clean", "pollution", "recycle", "plastic", "paper", "energy", "forest", "river", "earth", "green", "protect", "waste"]),
    ("business", "Business", "work", ["business", "customer", "product", "service", "market", "profit", "brand", "order", "deliver", "budget", "contract", "company"]),
    ("feelings_opinions", "Feelings & Opinions", "social", ["think", "believe", "agree", "prefer", "like", "dislike", "favorite", "idea", "reason", "opinion", "choice", "decide"]),
    ("problem_solving", "Problem Solving", "skill", ["problem", "answer", "solution", "plan", "try", "check", "fix", "improve", "mistake", "help", "explain", "review"]),
    ("story_adventure", "Story Adventure", "story", ["story", "hero", "quest", "magic", "castle", "forest", "dragon", "treasure", "secret", "brave", "journey", "victory"]),
]

ROUND_CONTEXTS = {
    "greetings": [
        ("hello", "I say ___ when I meet someone.", "Which word is used to greet someone?"),
        ("goodbye", "I say ___ when I leave.", "Which word is used when you leave?"),
        ("thanks", "I say ___ after someone helps me.", "Which word shows gratitude?"),
        ("please", "I say ___ when I ask politely.", "Which word makes a request polite?"),
        ("sorry", "I say ___ after I make a mistake.", "Which word is used to apologize?"),
        ("morning", "I eat breakfast in the ___.", "Which word names the early part of the day?"),
        ("evening", "I often relax at home in the ___.", "Which word names the later part of the day?"),
    ],
    "family": [
        ("mother", "My ___ takes care of our family.", "Which word names a female parent?"),
        ("father", "My ___ helps me fix my bike.", "Which word names a male parent?"),
        ("sister", "My ___ shares a room with me.", "Which word names a female sibling?"),
        ("brother", "My ___ plays soccer with me.", "Which word names a male sibling?"),
        ("parent", "A ___ cares for a child.", "Which word names a mother or father?"),
        ("child", "A ___ depends on adults for care.", "Which word names a young person?"),
        ("baby", "A ___ is too young to walk alone.", "Which word names a very young child?"),
    ],
    "school": [
        ("teacher", "The ___ explains the lesson.", "Which person teaches a class?"),
        ("student", "A ___ learns in class.", "Which person studies at school?"),
        ("class", "Our English ___ starts at nine.", "Which word names a group lesson?"),
        ("lesson", "Today our ___ is about animals.", "Which word names what students learn in one class?"),
        ("book", "I read a ___ in the library.", "Which object has pages to read?"),
        ("pen", "I write my name with a ___.", "Which object uses ink for writing?"),
        ("pencil", "I draw a line with a ___.", "Which object can write and be erased?"),
    ],
    "colors_shapes": [
        ("red", "A stop sign is usually ___.", "Which color is often used for stop signs?"),
        ("blue", "The clear sky is often ___.", "Which color is often used for the sky?"),
        ("green", "Fresh grass is ___.", "Which color is common for grass?"),
        ("yellow", "A ripe banana is often ___.", "Which color is common for bananas?"),
        ("black", "At night the sky can look ___.", "Which color is very dark?"),
        ("white", "Snow is usually ___.", "Which color is common for snow?"),
        ("circle", "A wheel has the shape of a ___.", "Which shape is round?"),
    ],
    "numbers_time": [
        ("one", "There is ___ sun in our sky.", "Which word names the number 1?"),
        ("two", "A bicycle has ___ wheels.", "Which word names the number 2?"),
        ("three", "A triangle has ___ sides.", "Which word names the number 3?"),
        ("first", "The winner finished in ___ place.", "Which word means number one in order?"),
        ("second", "The runner after first place is ___.", "Which word means number two in order?"),
        ("hour", "A class can last one ___.", "Which word names sixty minutes?"),
        ("minute", "Please wait one ___.", "Which word names a short unit of time?"),
    ],
    "food_drinks": [
        ("rice", "Many people eat ___ with dinner.", "Which food is a small white grain?"),
        ("bread", "I make a sandwich with ___.", "Which food is used for toast?"),
        ("egg", "A chicken can lay an ___.", "Which food has a shell and yolk?"),
        ("meat", "Chicken and beef are kinds of ___.", "Which food comes from animals?"),
        ("fish", "Salmon is a kind of ___.", "Which food comes from the water?"),
        ("soup", "I eat hot ___ with a spoon.", "Which food is a warm liquid dish?"),
        ("fruit", "An apple is a kind of ___.", "Which word names sweet food from plants?"),
    ],
    "animals": [
        ("cat", "A ___ says meow.", "Which animal often says meow?"),
        ("dog", "A ___ can bark.", "Which animal often barks?"),
        ("bird", "A ___ can fly in the sky.", "Which animal has wings and feathers?"),
        ("fish", "A ___ swims in water.", "Which animal lives in water?"),
        ("horse", "People can ride a ___.", "Which animal is often ridden?"),
        ("cow", "A ___ gives milk.", "Which farm animal gives milk?"),
        ("duck", "A ___ swims and quacks.", "Which bird often quacks?"),
    ],
    "body_health": [
        ("head", "I wear a hat on my ___.", "Which body part is above the neck?"),
        ("hand", "I hold a pencil in my ___.", "Which body part has fingers?"),
        ("foot", "I wear a shoe on my ___.", "Which body part goes inside a shoe?"),
        ("eye", "I see with my ___.", "Which body part is used for seeing?"),
        ("ear", "I hear music with my ___.", "Which body part is used for hearing?"),
        ("mouth", "I speak with my ___.", "Which body part is used for speaking?"),
        ("heart", "The ___ beats inside the chest.", "Which organ pumps blood?"),
    ],
    "home_rooms": [
        ("house", "My family lives in a ___.", "Which building can be a home?"),
        ("room", "My bed is in my ___.", "Which word names a space inside a house?"),
        ("kitchen", "We cook dinner in the ___.", "Which room is used for cooking?"),
        ("bedroom", "I sleep in the ___.", "Which room is used for sleeping?"),
        ("bathroom", "I brush my teeth in the ___.", "Which room has a sink or shower?"),
        ("door", "I open the ___ to enter.", "Which object lets you enter a room?"),
        ("window", "Sunlight comes through the ___.", "Which object lets you see outside?"),
    ],
    "clothes": [
        ("shirt", "I wear a ___ on my upper body.", "Which clothing item covers the upper body?"),
        ("pants", "I wear ___ on my legs.", "Which clothing item covers the legs?"),
        ("dress", "She wore a long ___ to the party.", "Which clothing item can be one piece?"),
        ("skirt", "A ___ is worn around the waist.", "Which clothing item is not pants?"),
        ("shoes", "I wear ___ on my feet.", "Which clothing item protects the feet?"),
        ("socks", "I wear ___ inside my shoes.", "Which clothing item covers the feet?"),
        ("hat", "I wear a ___ on my head.", "Which clothing item covers the head?"),
    ],
    "weather": [
        ("sunny", "It is ___ when the sun is bright.", "Which word describes bright weather?"),
        ("rainy", "It is ___ when water falls from clouds.", "Which word describes weather with rain?"),
        ("cloudy", "It is ___ when the sky has many clouds.", "Which word describes a sky with many clouds?"),
        ("windy", "It is ___ when the air moves strongly.", "Which word describes strong moving air?"),
        ("storm", "A ___ can bring thunder and heavy rain.", "Which weather event can be dangerous?"),
        ("snow", "In winter, ___ can cover the ground.", "Which weather word names frozen white flakes?"),
        ("hot", "Summer can feel very ___.", "Which word means high temperature?"),
    ],
    "daily_routines": [
        ("wake", "I ___ up at seven o'clock.", "Which action means to stop sleeping?"),
        ("brush", "I ___ my teeth every morning.", "Which action cleans teeth?"),
        ("wash", "I ___ my hands before eating.", "Which action uses water to clean?"),
        ("eat", "I ___ breakfast before school.", "Which action means to have food?"),
        ("drink", "I ___ water after running.", "Which action means to have a liquid?"),
        ("study", "I ___ English every day.", "Which action means to learn carefully?"),
        ("work", "My parents ___ during the day.", "Which action means to do a job?"),
    ],
    "sports": [
        ("soccer", "Players kick a ball in ___.", "Which sport uses feet to kick a ball?"),
        ("basketball", "Players shoot the ball into a hoop in ___.", "Which sport uses a hoop?"),
        ("tennis", "Players hit a ball with a racket in ___.", "Which sport uses a racket and net?"),
        ("swim", "I ___ across the pool.", "Which action means to move through water?"),
        ("run", "Athletes ___ around the track.", "Which action means to move fast on foot?"),
        ("jump", "Players ___ to reach the ball.", "Which action means to leave the ground?"),
        ("team", "A ___ works together to win.", "Which word names a group of players?"),
    ],
    "transport": [
        ("car", "My family drives a ___ to school.", "Which vehicle usually has four wheels?"),
        ("bus", "Many students ride the ___ together.", "Which large vehicle carries many passengers?"),
        ("train", "A ___ travels on rails.", "Which vehicle moves on tracks?"),
        ("bike", "I ride a ___ with two wheels.", "Which vehicle has pedals?"),
        ("plane", "A ___ flies through the sky.", "Which vehicle travels by air?"),
        ("boat", "A ___ moves across water.", "Which vehicle travels on water?"),
        ("taxi", "A ___ takes passengers for money.", "Which vehicle can be hired for a ride?"),
    ],
    "city_places": [
        ("city", "A ___ has many streets and buildings.", "Which place is larger than a town?"),
        ("street", "Cars move along the ___.", "Which place is a road in a city?"),
        ("park", "People walk and relax in the ___.", "Which public place has grass and trees?"),
        ("market", "People buy fresh food at the ___.", "Which place is used for buying and selling food?"),
        ("bank", "People keep money in a ___.", "Which place handles money?"),
        ("hotel", "Travelers sleep in a ___.", "Which place offers rooms for guests?"),
        ("museum", "You can see old objects in a ___.", "Which place displays history or art?"),
    ],
    "travel": [
        ("trip", "We took a ___ to the beach.", "Which word means a journey away from home?"),
        ("map", "A ___ helps us find the road.", "Which object shows places and routes?"),
        ("passport", "You need a ___ to enter many countries.", "Which document is used for international travel?"),
        ("hotel", "We stayed at a ___ during our vacation.", "Which place offers rooms for travelers?"),
        ("beach", "We swam at the ___.", "Which place has sand beside the sea?"),
        ("mountain", "We climbed a tall ___.", "Which landform is high and rocky?"),
        ("tour", "A guide led our city ___.", "Which word means a guided visit?"),
    ],
    "shopping": [
        ("shop", "I go to a ___ to buy clothes.", "Which place sells things?"),
        ("store", "The ___ opens at nine.", "Which place sells products?"),
        ("price", "The ___ tells how much it costs.", "Which word means the cost of something?"),
        ("money", "I need ___ to buy lunch.", "Which word names coins and bills?"),
        ("cheap", "This shirt is ___, so it costs little.", "Which word means low in price?"),
        ("expensive", "This phone is ___, so it costs a lot.", "Which word means high in price?"),
        ("cash", "I paid with ___ instead of a card.", "Which word means physical money?"),
    ],
    "technology": [
        ("computer", "I type homework on a ___.", "Which machine is used for many digital tasks?"),
        ("screen", "I watch videos on the ___.", "Which part shows images and text?"),
        ("keyboard", "I type letters on a ___.", "Which device has many keys?"),
        ("mouse", "I move the pointer with a ___.", "Which device controls the cursor?"),
        ("phone", "I call my friend with a ___.", "Which device is used for calls and messages?"),
        ("tablet", "A ___ is bigger than a phone but smaller than a laptop.", "Which flat device has a touch screen?"),
        ("camera", "I take photos with a ___.", "Which device takes pictures?"),
    ],
    "internet_media": [
        ("website", "I read news on a ___.", "Which online page can show information?"),
        ("email", "I sent the homework by ___.", "Which digital message uses an address?"),
        ("message", "I wrote a short ___ to my friend.", "Which word means a note sent to someone?"),
        ("video", "We watched a funny ___ online.", "Which media has moving pictures?"),
        ("photo", "I took a ___ with my camera.", "Which media is a still picture?"),
        ("music", "I listen to ___ with headphones.", "Which media is made of songs and sounds?"),
        ("search", "I ___ online to find information.", "Which action means to look for information?"),
    ],
    "work_jobs": [
        ("job", "A doctor has an important ___.", "Which word means paid work?"),
        ("worker", "A ___ does tasks for a company.", "Which person works at a job?"),
        ("manager", "The ___ leads the team.", "Which person organizes workers?"),
        ("meeting", "The team talks in a ___.", "Which event is used for group discussion?"),
        ("project", "We finished a science ___.", "Which word means a planned piece of work?"),
        ("report", "I wrote a ___ about sales.", "Which document gives information?"),
        ("office", "Many people work in an ___.", "Which place is used for business work?"),
    ],
    "nature": [
        ("tree", "A ___ has a trunk and leaves.", "Which plant can grow very tall?"),
        ("flower", "A ___ can smell sweet.", "Which plant is often colorful?"),
        ("river", "A ___ flows across the land.", "Which waterway moves in one direction?"),
        ("lake", "A ___ is water surrounded by land.", "Which body of water does not flow like a river?"),
        ("forest", "Many trees grow in a ___.", "Which place has many trees?"),
        ("mountain", "A ___ rises high above the land.", "Which landform is very high?"),
        ("ocean", "The ___ is a huge body of salt water.", "Which word names the largest kind of sea water?"),
    ],
    "emotions": [
        ("happy", "I feel ___ when I win.", "Which emotion means glad?"),
        ("sad", "I feel ___ when I lose something.", "Which emotion means unhappy?"),
        ("angry", "I feel ___ when someone is unfair.", "Which emotion means mad?"),
        ("afraid", "I feel ___ during a scary movie.", "Which emotion means scared?"),
        ("excited", "I feel ___ before a fun trip.", "Which emotion means thrilled?"),
        ("bored", "I feel ___ when nothing is interesting.", "Which emotion means not interested?"),
        ("calm", "I feel ___ after taking a deep breath.", "Which emotion means peaceful?"),
    ],
    "hobbies": [
        ("read", "I ___ books in my free time.", "Which hobby uses books or stories?"),
        ("draw", "I ___ pictures with a pencil.", "Which hobby makes pictures with lines?"),
        ("paint", "I ___ with colors and a brush.", "Which hobby uses paint and brushes?"),
        ("dance", "I ___ when music plays.", "Which hobby moves the body to music?"),
        ("sing", "I ___ my favorite song.", "Which hobby uses the voice musically?"),
        ("cook", "I ___ dinner for my family.", "Which hobby prepares food?"),
        ("garden", "I ___ by planting flowers.", "Which hobby grows plants?"),
    ],
    "music_arts": [
        ("song", "My favorite ___ is on the radio.", "Which word names a piece of music?"),
        ("music", "I listen to ___ while studying.", "Which word names organized sounds?"),
        ("piano", "A ___ has black and white keys.", "Which instrument has many keys?"),
        ("guitar", "A ___ has strings.", "Which instrument is played with strings?"),
        ("drum", "A ___ makes sound when you hit it.", "Which instrument is hit to make rhythm?"),
        ("voice", "A singer uses the ___.", "Which word names the sound from a person?"),
        ("artist", "An ___ creates paintings.", "Which person creates art?"),
    ],
    "science": [
        ("science", "We learn about nature in ___.", "Which subject studies the world?"),
        ("energy", "A battery stores ___.", "Which word means power to do work?"),
        ("light", "A lamp gives ___.", "Which word means brightness?"),
        ("sound", "A bell makes a loud ___.", "Which word names what we hear?"),
        ("plant", "A ___ needs water and sunlight.", "Which living thing grows from soil?"),
        ("animal", "A dog is an ___.", "Which living thing can move and eat?"),
        ("water", "People need ___ to live.", "Which liquid do people drink?"),
    ],
    "environment": [
        ("clean", "We keep the park ___.", "Which word means not dirty?"),
        ("pollution", "Smoke can cause air ___.", "Which word means harmful dirt in nature?"),
        ("recycle", "We ___ paper to use it again.", "Which action means to reuse materials?"),
        ("plastic", "A bottle can be made of ___.", "Which material is common in bottles and bags?"),
        ("paper", "I write notes on ___.", "Which material is used for books and notebooks?"),
        ("energy", "Solar panels make ___.", "Which word means power?"),
        ("forest", "A ___ has many trees.", "Which place should be protected for nature?"),
    ],
    "business": [
        ("business", "She started a small ___.", "Which word means a company or trade activity?"),
        ("customer", "A ___ buys a product.", "Which person buys from a business?"),
        ("product", "A phone is a popular ___.", "Which word means an item for sale?"),
        ("service", "A repair shop provides a ___.", "Which word means helpful work sold to customers?"),
        ("market", "Companies sell products in the ___.", "Which word names a place or system for trade?"),
        ("profit", "A company earns ___ when sales are higher than costs.", "Which word means money gained?"),
        ("brand", "A logo helps people know a ___.", "Which word names a company's identity?"),
    ],
    "feelings_opinions": [
        ("think", "I ___ this answer is correct.", "Which word means to use your mind?"),
        ("believe", "I ___ the story is true.", "Which word means to accept something as true?"),
        ("agree", "I ___ with your idea.", "Which word means to have the same opinion?"),
        ("prefer", "I ___ tea to coffee.", "Which word means to like one choice more?"),
        ("like", "I ___ this song.", "Which word means to enjoy something?"),
        ("dislike", "I ___ loud noise.", "Which word means to not like something?"),
        ("favorite", "My ___ color is blue.", "Which word means liked the most?"),
    ],
    "problem_solving": [
        ("problem", "We need to solve this ___.", "Which word means an issue to fix?"),
        ("answer", "I wrote the correct ___.", "Which word means a response to a question?"),
        ("solution", "The ___ fixed the issue.", "Which word means a way to solve a problem?"),
        ("plan", "We made a ___ before starting.", "Which word means a set of steps?"),
        ("try", "I will ___ again after a mistake.", "Which word means to attempt?"),
        ("check", "Please ___ your work.", "Which word means to inspect for mistakes?"),
        ("fix", "A mechanic can ___ the car.", "Which word means to repair?"),
    ],
    "story_adventure": [
        ("story", "The ___ has a beginning and an ending.", "Which word means a tale?"),
        ("hero", "The ___ saves the day.", "Which character is brave and helpful?"),
        ("quest", "The knight begins a dangerous ___.", "Which word means an adventurous mission?"),
        ("magic", "The wizard uses ___.", "Which word means supernatural power?"),
        ("castle", "The king lives in a ___.", "Which building is large and strong?"),
        ("forest", "The path goes through a dark ___.", "Which place has many trees?"),
        ("dragon", "The ___ breathes fire in the story.", "Which creature is large and mythical?"),
    ],
}

MATCH_BANKS = {
    "greetings": {
        "synonyms": [("hello", "hi"), ("goodbye", "farewell"), ("thanks", "gratitude"), ("please", "kindly"), ("sorry", "apologetic"), ("friend", "pal"), ("smile", "grin")],
        "antonyms": [("hello", "goodbye"), ("morning", "evening"), ("friend", "enemy"), ("smile", "frown"), ("welcome", "reject"), ("early", "late"), ("please", "demand")],
    },
    "family": {
        "synonyms": [("mother", "mom"), ("father", "dad"), ("sister", "sibling"), ("brother", "sibling"), ("baby", "infant"), ("grandma", "grandmother"), ("grandpa", "grandfather")],
        "antonyms": [("mother", "father"), ("parent", "child"), ("baby", "adult"), ("sister", "brother"), ("uncle", "aunt"), ("grandma", "grandpa"), ("young", "old")],
    },
    "school": {
        "synonyms": [("teacher", "instructor"), ("student", "learner"), ("class", "lesson group"), ("lesson", "class session"), ("book", "textbook"), ("exam", "test"), ("library", "study room")],
        "antonyms": [("teacher", "student"), ("question", "answer"), ("pass", "fail"), ("open", "close"), ("easy", "hard"), ("present", "absent"), ("quiet", "noisy")],
    },
    "colors_shapes": {
        "synonyms": [("red", "crimson"), ("blue", "azure"), ("green", "emerald"), ("yellow", "golden"), ("black", "dark"), ("white", "pale"), ("bright", "vivid")],
        "antonyms": [("black", "white"), ("bright", "dark"), ("circle", "line"), ("full", "empty"), ("wide", "narrow"), ("straight", "curved"), ("small", "large")],
    },
    "numbers_time": {
        "synonyms": [("one", "single"), ("two", "pair"), ("three", "trio"), ("first", "initial"), ("second", "next"), ("hour", "sixty minutes"), ("minute", "short time")],
        "antonyms": [("first", "last"), ("early", "late"), ("today", "yesterday"), ("morning", "night"), ("before", "after"), ("start", "finish"), ("fast", "slow")],
    },
    "food_drinks": {
        "synonyms": [("rice", "grain"), ("bread", "loaf"), ("egg", "oval food"), ("meat", "protein"), ("fish", "seafood"), ("soup", "broth"), ("juice", "fruit drink")],
        "antonyms": [("hot", "cold"), ("sweet", "sour"), ("fresh", "stale"), ("full", "hungry"), ("solid", "liquid"), ("raw", "cooked"), ("cheap", "expensive")],
    },
    "animals": {
        "synonyms": [("cat", "feline"), ("dog", "canine"), ("bird", "flying animal"), ("fish", "sea animal"), ("horse", "pony"), ("cow", "cattle"), ("rabbit", "bunny")],
        "antonyms": [("wild", "tame"), ("fast", "slow"), ("large", "small"), ("predator", "prey"), ("noisy", "quiet"), ("land", "water"), ("day", "night")],
    },
    "body_health": {
        "synonyms": [("head", "skull"), ("hand", "palm"), ("foot", "sole"), ("eye", "sight organ"), ("ear", "hearing organ"), ("doctor", "physician"), ("healthy", "well")],
        "antonyms": [("healthy", "sick"), ("tired", "rested"), ("strong", "weak"), ("clean", "dirty"), ("safe", "dangerous"), ("awake", "asleep"), ("pain", "comfort")],
    },
    "home_rooms": {
        "synonyms": [("house", "home"), ("room", "space"), ("kitchen", "cooking room"), ("bedroom", "sleeping room"), ("door", "entrance"), ("window", "opening"), ("garden", "yard")],
        "antonyms": [("inside", "outside"), ("open", "closed"), ("clean", "messy"), ("front", "back"), ("upstairs", "downstairs"), ("empty", "full"), ("bright", "dark")],
    },
    "clothes": {
        "synonyms": [("shirt", "top"), ("pants", "trousers"), ("dress", "gown"), ("shoes", "footwear"), ("hat", "cap"), ("coat", "overcoat"), ("jacket", "coat")],
        "antonyms": [("clean", "dirty"), ("new", "old"), ("tight", "loose"), ("wet", "dry"), ("warm", "cool"), ("formal", "casual"), ("light", "heavy")],
    },
    "weather": {
        "synonyms": [("sunny", "bright"), ("rainy", "wet"), ("cloudy", "overcast"), ("windy", "breezy"), ("storm", "tempest"), ("hot", "warm"), ("cold", "chilly")],
        "antonyms": [("hot", "cold"), ("sunny", "cloudy"), ("wet", "dry"), ("calm", "stormy"), ("warm", "cool"), ("clear", "foggy"), ("day", "night")],
    },
    "daily_routines": {
        "synonyms": [("wake", "rise"), ("brush", "clean"), ("wash", "rinse"), ("eat", "dine"), ("drink", "sip"), ("study", "learn"), ("work", "labor")],
        "antonyms": [("wake", "sleep"), ("start", "stop"), ("clean", "dirty"), ("work", "rest"), ("early", "late"), ("busy", "free"), ("fast", "slow")],
    },
    "sports": {
        "synonyms": [("soccer", "football"), ("basketball", "hoops"), ("tennis", "racket sport"), ("run", "sprint"), ("jump", "leap"), ("team", "squad"), ("coach", "trainer")],
        "antonyms": [("winner", "loser"), ("fast", "slow"), ("strong", "weak"), ("attack", "defense"), ("start", "finish"), ("win", "lose"), ("practice", "rest")],
    },
    "transport": {
        "synonyms": [("car", "automobile"), ("bus", "coach"), ("train", "railway car"), ("bike", "bicycle"), ("plane", "aircraft"), ("boat", "ship"), ("taxi", "cab")],
        "antonyms": [("arrive", "depart"), ("fast", "slow"), ("near", "far"), ("start", "stop"), ("left", "right"), ("safe", "dangerous"), ("empty", "full")],
    },
    "city_places": {
        "synonyms": [("city", "town"), ("street", "road"), ("park", "green space"), ("market", "bazaar"), ("bank", "financial place"), ("hotel", "inn"), ("cinema", "movie theater")],
        "antonyms": [("city", "village"), ("busy", "quiet"), ("open", "closed"), ("public", "private"), ("near", "far"), ("inside", "outside"), ("old", "new")],
    },
    "travel": {
        "synonyms": [("trip", "journey"), ("map", "guide chart"), ("passport", "travel document"), ("hotel", "inn"), ("beach", "shore"), ("mountain", "peak"), ("tour", "guided trip")],
        "antonyms": [("arrive", "depart"), ("near", "far"), ("domestic", "foreign"), ("pack", "unpack"), ("lost", "found"), ("north", "south"), ("start", "finish")],
    },
    "shopping": {
        "synonyms": [("shop", "store"), ("price", "cost"), ("money", "cash"), ("cheap", "low-cost"), ("expensive", "costly"), ("receipt", "proof of purchase"), ("sale", "discount")],
        "antonyms": [("cheap", "expensive"), ("buy", "sell"), ("cash", "credit"), ("new", "used"), ("open", "closed"), ("save", "spend"), ("profit", "loss")],
    },
    "technology": {
        "synonyms": [("computer", "PC"), ("screen", "display"), ("keyboard", "keys"), ("mouse", "pointer device"), ("phone", "mobile"), ("tablet", "slate"), ("password", "passcode")],
        "antonyms": [("online", "offline"), ("upload", "download"), ("on", "off"), ("connect", "disconnect"), ("public", "private"), ("secure", "unsafe"), ("new", "outdated")],
    },
    "internet_media": {
        "synonyms": [("website", "site"), ("email", "digital mail"), ("message", "note"), ("video", "clip"), ("photo", "picture"), ("music", "song"), ("search", "look up")],
        "antonyms": [("online", "offline"), ("upload", "download"), ("public", "private"), ("play", "pause"), ("send", "receive"), ("like", "dislike"), ("open", "closed")],
    },
    "work_jobs": {
        "synonyms": [("job", "position"), ("worker", "employee"), ("manager", "supervisor"), ("meeting", "conference"), ("project", "assignment"), ("report", "summary"), ("task", "duty")],
        "antonyms": [("hire", "fire"), ("start", "finish"), ("busy", "free"), ("success", "failure"), ("early", "late"), ("profit", "loss"), ("work", "rest")],
    },
    "nature": {
        "synonyms": [("tree", "plant"), ("flower", "blossom"), ("river", "stream"), ("lake", "pond"), ("forest", "woods"), ("mountain", "peak"), ("ocean", "sea")],
        "antonyms": [("land", "water"), ("dry", "wet"), ("high", "low"), ("deep", "shallow"), ("wild", "urban"), ("natural", "artificial"), ("alive", "dead")],
    },
    "emotions": {
        "synonyms": [("happy", "glad"), ("sad", "unhappy"), ("angry", "mad"), ("afraid", "scared"), ("excited", "thrilled"), ("bored", "uninterested"), ("calm", "peaceful")],
        "antonyms": [("happy", "sad"), ("angry", "calm"), ("afraid", "brave"), ("excited", "bored"), ("proud", "ashamed"), ("shy", "confident"), ("worried", "relaxed")],
    },
    "hobbies": {
        "synonyms": [("read", "study"), ("draw", "sketch"), ("paint", "color"), ("dance", "move rhythmically"), ("sing", "vocalize"), ("cook", "prepare food"), ("collect", "gather")],
        "antonyms": [("start", "stop"), ("play", "work"), ("watch", "ignore"), ("listen", "speak"), ("active", "inactive"), ("create", "destroy"), ("indoor", "outdoor")],
    },
    "music_arts": {
        "synonyms": [("song", "tune"), ("music", "melody"), ("piano", "keyboard instrument"), ("guitar", "string instrument"), ("drum", "percussion"), ("voice", "vocal sound"), ("artist", "creator")],
        "antonyms": [("loud", "quiet"), ("fast", "slow"), ("high", "low"), ("start", "finish"), ("solo", "group"), ("modern", "classic"), ("bright", "dull")],
    },
    "science": {
        "synonyms": [("science", "knowledge study"), ("energy", "power"), ("light", "brightness"), ("sound", "noise"), ("plant", "green organism"), ("animal", "living creature"), ("planet", "world")],
        "antonyms": [("light", "dark"), ("hot", "cold"), ("solid", "liquid"), ("push", "pull"), ("rise", "fall"), ("natural", "artificial"), ("true", "false")],
    },
    "environment": {
        "synonyms": [("clean", "pure"), ("pollution", "contamination"), ("recycle", "reuse"), ("plastic", "synthetic material"), ("paper", "sheet material"), ("protect", "guard"), ("waste", "trash")],
        "antonyms": [("clean", "dirty"), ("protect", "harm"), ("recycle", "waste"), ("green", "polluted"), ("safe", "dangerous"), ("save", "spend"), ("fresh", "stale")],
    },
    "business": {
        "synonyms": [("business", "company activity"), ("customer", "client"), ("product", "item for sale"), ("service", "help offered"), ("market", "trade place"), ("profit", "gain"), ("brand", "label")],
        "antonyms": [("profit", "loss"), ("buy", "sell"), ("customer", "seller"), ("order", "cancel"), ("income", "expense"), ("success", "failure"), ("increase", "decrease")],
    },
    "feelings_opinions": {
        "synonyms": [("think", "consider"), ("believe", "trust"), ("agree", "accept"), ("prefer", "favor"), ("like", "enjoy"), ("favorite", "preferred"), ("idea", "thought")],
        "antonyms": [("agree", "disagree"), ("like", "dislike"), ("accept", "reject"), ("sure", "unsure"), ("favorite", "least favorite"), ("yes", "no"), ("decide", "hesitate")],
    },
    "problem_solving": {
        "synonyms": [("problem", "issue"), ("answer", "response"), ("solution", "fix"), ("plan", "strategy"), ("try", "attempt"), ("check", "inspect"), ("improve", "upgrade")],
        "antonyms": [("problem", "solution"), ("right", "wrong"), ("success", "failure"), ("fix", "break"), ("help", "harm"), ("clear", "confusing"), ("easy", "difficult")],
    },
    "story_adventure": {
        "synonyms": [("story", "tale"), ("hero", "champion"), ("quest", "mission"), ("magic", "sorcery"), ("castle", "fortress"), ("forest", "woods"), ("treasure", "riches")],
        "antonyms": [("hero", "villain"), ("brave", "afraid"), ("secret", "known fact"), ("victory", "defeat"), ("start", "end"), ("safe", "dangerous"), ("ordinary", "magical")],
    },
}

EMOJI_BY_WORD = {
    "hello": "\U0001f44b", "goodbye": "\U0001f44b", "thanks": "\U0001f64f", "please": "\U0001f64f", "sorry": "\U0001f97a", "morning": "\U0001f305", "evening": "\U0001f306",
    "mother": "\U0001f469", "father": "\U0001f468", "sister": "\U0001f467", "brother": "\U0001f466", "baby": "\U0001f476", "grandma": "\U0001f475", "grandpa": "\U0001f474",
    "teacher": "\U0001f9d1\u200d\U0001f3eb", "student": "\U0001f9d1\u200d\U0001f393", "book": "\U0001f4d8", "pen": "\U0001f58a", "pencil": "\u270f\ufe0f", "desk": "\U0001fa91", "library": "\U0001f4da",
    "red": "\U0001f7e5", "blue": "\U0001f7e6", "green": "\U0001f7e9", "yellow": "\U0001f7e8", "circle": "\u2b55", "square": "\U0001f7e7", "star": "\u2b50",
    "one": "1\ufe0f\u20e3", "two": "2\ufe0f\u20e3", "three": "3\ufe0f\u20e3", "hour": "\U0001f552", "minute": "\u23f1\ufe0f", "today": "\U0001f4c5", "tomorrow": "\U0001f305",
    "rice": "\U0001f35a", "bread": "\U0001f35e", "egg": "\U0001f95a", "meat": "\U0001f969", "fish": "\U0001f41f", "soup": "\U0001f372", "apple": "\U0001f34e",
    "cat": "\U0001f408", "dog": "\U0001f415", "bird": "\U0001f426", "fish": "\U0001f41f", "horse": "\U0001f40e", "cow": "\U0001f404", "duck": "\U0001f986", "lion": "\U0001f981",
    "head": "\U0001f9d1", "hand": "\u270b", "foot": "\U0001f9b6", "eye": "\U0001f441", "ear": "\U0001f442", "mouth": "\U0001f444", "heart": "\u2764\ufe0f", "doctor": "\U0001f9d1\u200d\u2695\ufe0f",
    "house": "\U0001f3e0", "room": "\U0001f6cf\ufe0f", "kitchen": "\U0001f373", "bedroom": "\U0001f6cf\ufe0f", "bathroom": "\U0001f6bf", "door": "\U0001f6aa", "window": "\U0001fa9f",
    "shirt": "\U0001f455", "pants": "\U0001f456", "dress": "\U0001f457", "skirt": "\U0001f457", "shoes": "\U0001f45f", "socks": "\U0001f9e6", "hat": "\U0001f452",
    "sunny": "\u2600\ufe0f", "rainy": "\U0001f327\ufe0f", "cloudy": "\u2601\ufe0f", "windy": "\U0001f32c\ufe0f", "storm": "\u26c8\ufe0f", "snow": "\u2744\ufe0f", "umbrella": "\u2602\ufe0f",
    "wake": "\u23f0", "brush": "\U0001faa5", "wash": "\U0001f9fc", "eat": "\U0001f374", "drink": "\U0001f964", "study": "\U0001f4d6", "work": "\U0001f4bc",
    "soccer": "\u26bd", "basketball": "\U0001f3c0", "tennis": "\U0001f3be", "swim": "\U0001f3ca", "run": "\U0001f3c3", "jump": "\U0001f998", "team": "\U0001f465",
    "car": "\U0001f697", "bus": "\U0001f68c", "train": "\U0001f686", "bike": "\U0001f6b2", "plane": "\u2708\ufe0f", "boat": "\u26f5", "taxi": "\U0001f695",
    "city": "\U0001f3d9\ufe0f", "street": "\U0001f6e3\ufe0f", "park": "\U0001f3de\ufe0f", "market": "\U0001f6d2", "bank": "\U0001f3e6", "hotel": "\U0001f3e8", "museum": "\U0001f3db\ufe0f",
    "trip": "\U0001f9f3", "map": "\U0001f5fa\ufe0f", "passport": "\U0001f6c2", "beach": "\U0001f3d6\ufe0f", "mountain": "\u26f0\ufe0f", "camera": "\U0001f4f7", "luggage": "\U0001f9f3",
    "shop": "\U0001f6cd\ufe0f", "store": "\U0001f3ec", "price": "\U0001f3f7\ufe0f", "money": "\U0001f4b5", "cash": "\U0001f4b5", "card": "\U0001f4b3", "receipt": "\U0001f9fe",
    "computer": "\U0001f4bb", "screen": "\U0001f5a5\ufe0f", "keyboard": "\u2328\ufe0f", "mouse": "\U0001f5b1\ufe0f", "phone": "\U0001f4f1", "tablet": "\U0001f4f1", "camera": "\U0001f4f7",
    "website": "\U0001f310", "email": "\U0001f4e7", "message": "\U0001f4ac", "video": "\U0001f3a5", "photo": "\U0001f5bc\ufe0f", "music": "\U0001f3b5", "search": "\U0001f50d",
    "job": "\U0001f4bc", "worker": "\U0001f477", "manager": "\U0001f9d1\u200d\U0001f4bc", "meeting": "\U0001f465", "project": "\U0001f4cb", "report": "\U0001f4c4", "office": "\U0001f3e2",
    "tree": "\U0001f333", "flower": "\U0001f33c", "river": "\U0001f30a", "lake": "\U0001f30a", "forest": "\U0001f332", "mountain": "\u26f0\ufe0f", "ocean": "\U0001f30a",
    "happy": "\U0001f600", "sad": "\U0001f622", "angry": "\U0001f620", "afraid": "\U0001f628", "excited": "\U0001f929", "bored": "\U0001f611", "calm": "\U0001f60c",
    "read": "\U0001f4d6", "draw": "\U0001f58c\ufe0f", "paint": "\U0001f3a8", "dance": "\U0001f483", "sing": "\U0001f3a4", "cook": "\U0001f373", "garden": "\U0001fab4",
    "song": "\U0001f3b6", "piano": "\U0001f3b9", "guitar": "\U0001f3b8", "drum": "\U0001f941", "voice": "\U0001f399\ufe0f", "artist": "\U0001f9d1\u200d\U0001f3a8", "stage": "\U0001f3ad",
    "science": "\U0001f52c", "energy": "\u26a1", "light": "\U0001f4a1", "sound": "\U0001f50a", "plant": "\U0001fab4", "animal": "\U0001f43e", "planet": "\U0001fa90",
    "clean": "\U0001f9fc", "pollution": "\U0001f3ed", "recycle": "\u267b\ufe0f", "plastic": "\U0001f9f4", "paper": "\U0001f4c4", "protect": "\U0001f6e1\ufe0f", "waste": "\U0001f5d1\ufe0f",
    "business": "\U0001f4bc", "customer": "\U0001f6d2", "product": "\U0001f4e6", "service": "\U0001f91d", "market": "\U0001f3ea", "profit": "\U0001f4c8", "brand": "\U0001f3f7\ufe0f",
    "think": "\U0001f914", "believe": "\U0001f64c", "agree": "\U0001f44d", "prefer": "\u2b50", "like": "\U0001f44d", "dislike": "\U0001f44e", "idea": "\U0001f4a1",
    "problem": "\u2753", "answer": "\u2705", "solution": "\U0001f9e9", "plan": "\U0001f4dd", "try": "\U0001f3af", "check": "\u2705", "fix": "\U0001f527",
    "story": "\U0001f4d6", "hero": "\U0001f9b8", "quest": "\U0001f5fa\ufe0f", "magic": "\U0001fa84", "castle": "\U0001f3f0", "forest": "\U0001f332", "dragon": "\U0001f409",
}

THEME_EMOJI = {
    "social": "\U0001f44b",
    "home": "\U0001f3e0",
    "study": "\U0001f4d8",
    "visual": "\U0001f3a8",
    "time": "\u23f0",
    "food": "\U0001f35d",
    "nature": "\U0001f333",
    "health": "\U0001fa7a",
    "style": "\U0001f455",
    "life": "\U0001f4c5",
    "sport": "\u26bd",
    "travel": "\u2708\ufe0f",
    "city": "\U0001f3d9\ufe0f",
    "shop": "\U0001f6d2",
    "tech": "\U0001f4bb",
    "media": "\U0001f4f1",
    "work": "\U0001f4bc",
    "art": "\U0001f3a8",
    "skill": "\U0001f9e9",
    "story": "\U0001f3f0",
}

NOTO_EMOJI_VERSION = "v2.051"
NOTO_EMOJI_BASE_URL = (
    "https://cdn.jsdelivr.net/gh/googlefonts/noto-emoji"
    f"@{NOTO_EMOJI_VERSION}/png/512"
)
NOTO_EMOJI_SOURCE_URL = "https://github.com/googlefonts/noto-emoji"


def noto_emoji_png_url(emoji: str) -> str:
    codepoints = []
    for character in emoji:
        codepoint = ord(character)
        if codepoint == 0xFE0F:
            continue
        codepoints.append(f"{codepoint:04x}")
    filename = "emoji_u" + "_".join(codepoints) + ".png"
    return f"{NOTO_EMOJI_BASE_URL}/{filename}"


def scramble(word: str) -> str:
    chars = list(word.upper())
    if len(chars) < 4:
        return " ".join(reversed(chars))
    return " ".join(chars[1::2] + chars[0::2])


def sql(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def pick_words(words, start, count):
    return [words[(start + index) % len(words)] for index in range(count)]


def choices(options, answer, offset=0, size=4):
    pool = [answer]
    for index in range(len(options)):
        candidate = options[(offset + index) % len(options)]
        if candidate not in pool:
            pool.append(candidate)
        if len(pool) == size:
            break
    return pool


def fill_blank_question(theme_name, words, index):
    context_items = ROUND_CONTEXTS.get(theme_name.lower().replace(" & ", "_").replace(" ", "_"))
    if context_items:
        word, sentence, _question = context_items[index % len(context_items)]
        clue = f"Fill in the blank: {sentence}"
    else:
        word = words[index % len(words)]
        clue = f"Fill in the blank with the best {theme_name} word: ___."
    payload = {
        "type": "fill_blank",
        "choices": choices(words, word, index + 1),
        "hint": "Choose the word that best completes the sentence.",
    }
    return clue, word, payload


def unscramble_question(theme_name, words, index):
    word = words[(index + 2) % len(words)]
    clue = f"Unscramble the letters to make a {theme_name} word: {scramble(word)}"
    payload = {
        "type": "unscramble",
        "choices": choices(words, word, index + 3),
        "hint": "Pick the correctly spelled word.",
    }
    return clue, word, payload


def image_question(theme_name, theme_key, words, index):
    word = words[(index + 4) % len(words)]
    clue = "Look at the picture and choose the English word."
    emoji = EMOJI_BY_WORD.get(word, THEME_EMOJI.get(theme_key, "\U0001f5bc\ufe0f"))
    payload = {
        "type": "image_choice",
        "choices": choices(words, word, index + 5),
        "hint": f"Topic: {theme_name}",
        "image_url": noto_emoji_png_url(emoji),
        "image_emoji": emoji,
        "image_alt": f"{word} picture",
        "image_source_name": "Google Noto Emoji",
        "image_source_url": NOTO_EMOJI_SOURCE_URL,
    }
    return clue, word, payload


def match_question(code, match_type, index):
    pair_list = MATCH_BANKS[code][match_type]
    left, answer = pair_list[index % len(pair_list)]
    answer_options = [item[1] for item in pair_list]
    if match_type == "synonyms":
        clue = f"Match the closest synonym for '{left}'."
        qtype = "synonym_match"
        hint = "Choose the word or phrase with the closest meaning."
    else:
        clue = f"Match the best opposite or contrast for '{left}'."
        qtype = "antonym_match"
        hint = "Choose the word or phrase with the opposite meaning."
    payload = {
        "type": qtype,
        "choices": choices(answer_options, answer, index + 1),
        "hint": hint,
        "match_left": left,
    }
    return clue, answer, payload


def short_question(theme_name, words, index):
    context_items = ROUND_CONTEXTS.get(theme_name.lower().replace(" & ", "_").replace(" ", "_"))
    if context_items:
        word, _sentence, clue = context_items[index % len(context_items)]
    else:
        word = words[index % len(words)]
        clue = f"Which word best fits the {theme_name} topic?"
    payload = {
        "type": "topic_quiz",
        "choices": choices(words, word, index + 7),
        "hint": "Read the question and choose the best topic word.",
    }
    return clue, word, payload


def question_for_round(code, theme_name, theme_key, words, node_order, question_index):
    if node_order == 1:
        return fill_blank_question(theme_name, words, question_index)
    if node_order == 2:
        return unscramble_question(theme_name, words, question_index)
    if node_order == 3:
        return image_question(theme_name, theme_key, words, question_index)
    if node_order == 4:
        return match_question(code, "synonyms", question_index)
    if node_order == 5:
        return match_question(code, "antonyms", question_index)
    return short_question(theme_name, words, question_index)


def boss_questions(code, theme_name, theme_key, words):
    builders = [
        lambda i: fill_blank_question(theme_name, words, i),
        lambda i: fill_blank_question(theme_name, words, i + 3),
        lambda i: fill_blank_question(theme_name, words, i + 6),
        lambda i: unscramble_question(theme_name, words, i),
        lambda i: unscramble_question(theme_name, words, i + 3),
        lambda i: unscramble_question(theme_name, words, i + 6),
        lambda i: image_question(theme_name, theme_key, words, i),
        lambda i: image_question(theme_name, theme_key, words, i + 3),
        lambda i: image_question(theme_name, theme_key, words, i + 6),
        lambda i: match_question(code, "synonyms", i),
        lambda i: match_question(code, "synonyms", i + 3),
        lambda i: match_question(code, "antonyms", i),
        lambda i: match_question(code, "antonyms", i + 3),
        lambda i: short_question(theme_name, words, i),
        lambda i: short_question(theme_name, words, i + 3),
    ]
    questions = []
    for index, builder in enumerate(builders):
        clue, answer, payload = builder(index)
        payload["review"] = True
        questions.append((clue, answer, payload))
    return questions


def image_seed_entries():
    entries = []
    seen = set()
    for code, name, theme_key, words in THEMES:
        for word in words:
            key = (code, word)
            if key in seen:
                continue
            seen.add(key)
            emoji = EMOJI_BY_WORD.get(
                word,
                THEME_EMOJI.get(theme_key, "\U0001f5bc\ufe0f"),
            )
            entries.append(
                {
                    "world_code": code,
                    "answer": word,
                    "image_url": noto_emoji_png_url(emoji),
                    "image_emoji": emoji,
                    "image_alt": f"{word} picture",
                    "image_source_name": "Google Noto Emoji",
                    "image_source_url": NOTO_EMOJI_SOURCE_URL,
                    "world_name": name,
                }
            )
    return entries


def write_round3_image_update_sql(entries):
    out = []
    out.append("-- WordQuest Round 3/Boss image URL update")
    out.append("-- Uses pinned Google Noto Emoji PNG assets. These are stable, non-AI-generated illustrations.")
    out.append("-- Run after data/supabase_v1.sql and data/supabase_30_worlds_seed.sql.")
    out.append("")
    out.append("begin;")
    out.append("")
    out.append(
        "with image_seed(world_code, answer, image_url, image_alt, image_source_name, image_source_url) as ("
    )
    values = []
    for entry in entries:
        values.append(
            "  ("
            f"{sql(entry['world_code'])}, "
            f"{sql(entry['answer'])}, "
            f"{sql(entry['image_url'])}, "
            f"{sql(entry['image_alt'])}, "
            f"{sql(entry['image_source_name'])}, "
            f"{sql(entry['image_source_url'])}"
            ")"
        )
    out.append("values")
    out.append(",\n".join(values))
    out.append(")")
    out.append("update public.questions q")
    out.append("set")
    out.append("  payload_json = coalesce(q.payload_json, '{}'::jsonb) || jsonb_build_object(")
    out.append("    'image_url', s.image_url,")
    out.append("    'image_alt', s.image_alt,")
    out.append("    'image_source_name', s.image_source_name,")
    out.append("    'image_source_url', s.image_source_url")
    out.append("  ),")
    out.append("  updated_at = now()")
    out.append("from public.worlds w")
    out.append("join image_seed s on s.world_code = w.code")
    out.append("where q.world_id = w.id")
    out.append("  and q.is_active = true")
    out.append("  and q.payload_json ->> 'type' = 'image_choice'")
    out.append("  and q.answer = s.answer;")
    out.append("")
    out.append("commit;")
    out.append("")
    out.append("select")
    out.append("  w.code as world_code,")
    out.append("  n.order_index as node_order,")
    out.append("  q.answer,")
    out.append("  q.payload_json ->> 'image_url' as image_url")
    out.append("from public.questions q")
    out.append("join public.worlds w on w.id = q.world_id")
    out.append("join public.nodes n on n.id = q.node_id")
    out.append("where q.is_active = true")
    out.append("  and q.payload_json ->> 'type' = 'image_choice'")
    out.append("order by w.order_index, n.order_index, q.created_at;")

    target = Path(__file__).resolve().parents[1] / "data" / "supabase_round3_images_update.sql"
    target.write_text("\n".join(out), encoding="utf-8")


def main():
    out = []
    world_codes = [code for code, *_ in THEMES]
    out.append("-- WordQuest 30-world vocabulary seed")
    out.append("-- Round plan: fill blank, unscramble, image choice, synonym match, antonym match, topic quiz, mixed boss.")
    out.append("-- Run data/supabase_v1.sql first, then run this file in Supabase SQL Editor.")
    out.append("")
    out.append("begin;")
    out.append("")
    out.append("alter table public.questions")
    out.append("  add column if not exists node_id uuid references public.nodes(id) on delete set null;")
    out.append("")
    out.append("insert into public.difficulty_levels (id, code, name, weight)")
    out.append("values (1, 'easy', 'Easy', 1), (2, 'medium', 'Medium', 2), (3, 'hard', 'Hard', 3)")
    out.append("on conflict (id) do update set code = excluded.code, name = excluded.name, weight = excluded.weight;")
    out.append("")
    out.append("insert into public.categories (code, name, description, sort_order, is_active)")
    out.append("values ('vocab', 'Vocabulary', 'Word and language practice', 1, true)")
    out.append("on conflict (code) do update set name = excluded.name, description = excluded.description, sort_order = excluded.sort_order, is_active = excluded.is_active;")
    out.append("")
    out.append("with seed_worlds(code, name, order_index, theme_key) as (")
    world_values = []
    for index, (code, name, theme_key, _words) in enumerate(THEMES, start=1):
        world_values.append(f"  ({sql(code)}, {sql(name)}, {index}, {sql(theme_key)})")
    out.append("values")
    out.append(",\n".join(world_values))
    out.append(")")
    out.append("insert into public.worlds (code, name, order_index, theme_key, is_active)")
    out.append("select code, name, order_index, theme_key, true from seed_worlds")
    out.append("on conflict (code) do update set name = excluded.name, order_index = excluded.order_index, theme_key = excluded.theme_key, is_active = true;")
    out.append("")
    out.append("update public.worlds")
    out.append("set is_active = false")
    out.append("where code not in (" + ", ".join(sql(code) for code in world_codes) + ");")
    out.append("")
    out.append("with node_seed(world_code, node_type, order_index, unlock_level, title) as (")
    node_values = []
    for world_index, (code, name, *_rest) in enumerate(THEMES, start=1):
        unlock_level = max(1, 1 + ((world_index - 1) // 2))
        titles = [
            "Fill the Blank",
            "Unscramble",
            "Picture Words",
            "Synonym Match",
            "Antonym Match",
            "Topic Quiz",
        ]
        for node_order, title in enumerate(titles, start=1):
            node_values.append(
                f"  ({sql(code)}, 'battle', {node_order}, {unlock_level}, {sql(f'{name}: {title}')})"
            )
        node_values.append(
            f"  ({sql(code)}, 'boss', 7, {unlock_level}, {sql(f'{name}: Boss Review')})"
        )
    out.append("values")
    out.append(",\n".join(node_values))
    out.append(")")
    out.append("insert into public.nodes (world_id, node_type, order_index, unlock_level, title)")
    out.append("select w.id, ns.node_type, ns.order_index, ns.unlock_level, ns.title")
    out.append("from node_seed ns")
    out.append("join public.worlds w on w.code = ns.world_code")
    out.append("on conflict (world_id, order_index) do update set")
    out.append("  node_type = excluded.node_type, unlock_level = excluded.unlock_level, title = excluded.title;")
    out.append("")
    out.append("update public.questions")
    out.append("set is_active = false")
    out.append("where world_id in (select id from public.worlds where code in (" + ", ".join(sql(code) for code in world_codes) + "));")
    out.append("")
    out.append("with question_seed(world_code, node_order, mode, difficulty_id, clue, answer, payload_json) as (")
    q_values = []
    for code, name, theme_key, words in THEMES:
        for node_order in range(1, 7):
            for question_index in range(7):
                clue, answer, payload = question_for_round(
                    code, name, theme_key, words, node_order, question_index
                )
                difficulty_id = 1 if node_order <= 2 else 2 if node_order <= 4 else 3
                q_values.append(
                    f"  ({sql(code)}, {node_order}, 'battle', {difficulty_id}, {sql(clue)}, {sql(answer)}, {sql(json.dumps(payload, ensure_ascii=True))}::jsonb)"
                )
        for clue, answer, payload in boss_questions(code, name, theme_key, words):
            q_values.append(
                f"  ({sql(code)}, 7, 'boss', 3, {sql(clue)}, {sql(answer)}, {sql(json.dumps(payload, ensure_ascii=True))}::jsonb)"
            )
    out.append("values")
    out.append(",\n".join(q_values))
    out.append(")")
    out.append("insert into public.questions (category_id, difficulty_id, world_id, node_id, mode, clue, answer, answer_normalized, payload_json, explanation, source, is_active)")
    out.append("select c.id, qs.difficulty_id, w.id, n.id, qs.mode, qs.clue, qs.answer, public.normalize_text(qs.answer), qs.payload_json,")
    out.append("       'Vocabulary practice for ' || w.name, 'wordquest_30_world_seed', true")
    out.append("from question_seed qs")
    out.append("join public.categories c on c.code = 'vocab'")
    out.append("join public.worlds w on w.code = qs.world_code")
    out.append("join public.nodes n on n.world_id = w.id and n.order_index = qs.node_order;")
    out.append("")
    out.append("insert into public.progression (profile_id, world_id, world_state)")
    out.append("select p.id, w.id, case when w.order_index = 1 then 'active' else 'locked' end")
    out.append("from public.profiles p")
    out.append("cross join public.worlds w")
    out.append("where w.is_active = true")
    out.append("on conflict (profile_id, world_id) do nothing;")
    out.append("")
    out.append("commit;")
    out.append("")
    out.append("select")
    out.append("  (select count(*) from public.worlds where is_active = true) as active_worlds,")
    out.append("  (select count(*) from public.nodes n join public.worlds w on w.id = n.world_id where w.is_active = true) as active_nodes,")
    out.append("  (select count(*) from public.questions q join public.worlds w on w.id = q.world_id where w.is_active = true and q.is_active = true and q.source = 'wordquest_30_world_seed') as seeded_questions;")
    out.append("")
    out.append("select q.payload_json ->> 'type' as question_type, count(*)")
    out.append("from public.questions q")
    out.append("join public.worlds w on w.id = q.world_id")
    out.append("where w.is_active = true and q.is_active = true and q.source = 'wordquest_30_world_seed'")
    out.append("group by q.payload_json ->> 'type'")
    out.append("order by question_type;")

    target = Path(__file__).resolve().parents[1] / "data" / "supabase_30_worlds_seed.sql"
    target.write_text("\n".join(out), encoding="utf-8")
    write_round3_image_update_sql(image_seed_entries())


if __name__ == "__main__":
    main()
