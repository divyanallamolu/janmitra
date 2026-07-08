import csv
import random
import uuid
from datetime import datetime, timedelta

def generate_indian_name():
    first = ["Aarav", "Vihaan", "Aditya", "Sai", "Arjun", "Krishna", "Ishaan", "Shaurya", "Ayaan", "Dhruv", "Riya", "Aanya", "Diya", "Ananya", "Saanvi", "Kavya", "Sneha", "Pooja", "Neha", "Swati", "Ramesh", "Suresh", "Raju", "Lakshmi", "Bhavani", "Srinivas", "Karthik", "Priyanka", "Anjali"]
    last = ["Reddy", "Rao", "Naidu", "Sharma", "Verma", "Patil", "Singh", "Kumar", "Das", "Gupta", "Choudhary", "Jain", "Bhat", "Gowda", "Iyer", "Pillai", "Nair", "Menon"]
    return f"{random.choice(first)} {random.choice(last)}"

def generate_phone():
    return f"+91-{random.randint(60000, 99999)}{random.randint(10000, 99999)}"

categories = [
    'Roads', 'Drinking Water', 'Schools', 'Healthcare', 'Garbage', 'Drainage', 'Street Lights', 
    'Electricity', 'Public Transport', 'Bridges', 'Government Buildings', 'Parks', 'Flooding', 
    'Sanitation', 'Bus Stops', 'Community Halls', 'Anganwadi Centres', 'Libraries', 'Markets'
]
languages = [
    'English', 'Hindi', 'Telugu', 'Tamil', 'Kannada', 'Malayalam', 'Marathi', 'Gujarati', 'Punjabi', 
    'Bengali', 'Odia', 'Assamese', 'Urdu', 'Konkani', 'Manipuri', 'Nepali', 'Bodo', 'Dogri', 
    'Kashmiri', 'Maithili', 'Santali', 'Sindhi'
]
severities = ['Low', 'Medium', 'High', 'Critical']
statuses = ['Received', 'Under Review', 'Verified', 'Planned', 'Completed']

# Translations mapping for a generic issue in 22 languages
translations = {
    'Roads': {
        'English': 'The road in our area is heavily damaged and needs urgent repair.',
        'Hindi': 'हमारे इलाके में सड़क बहुत खराब है और तत्काल मरम्मत की आवश्यकता है।',
        'Telugu': 'మా ప్రాంతంలో రహదారి తీవ్రంగా దెబ్బతింది మరియు అత్యవసర మరమ్మత్తు అవసరం.',
        'Tamil': 'எங்கள் பகுதியில் சாலை மிகவும் சேதமடைந்துள்ளது, அவசர பழுது தேவை.',
        'Kannada': 'ನಮ್ಮ ಪ್ರದೇಶದಲ್ಲಿ ರಸ್ತೆ ತುಂಬಾ ಹಾನಿಗೊಳಗಾಗಿದೆ ಮತ್ತು ತುರ್ತು ದುರಸ್ತಿ ಅಗತ್ಯವಿದೆ.',
        'Malayalam': 'ഞങ്ങളുടെ പ്രദേശത്തെ റോഡ് തകർന്നു, അടിയന്തര അറ്റകുറ്റപ്പണി ആവശ്യമാണ്.',
        'Marathi': 'आमच्या परिसरातील रस्ता अत्यंत खराब झाला असून तातडीने दुरुस्तीची गरज आहे.',
        'Gujarati': 'અમારા વિસ્તારમાં રસ્તો ખૂબ ખરાબ છે અને તાત્કાલિક સમારકામની જરૂર છે.',
        'Punjabi': 'ਸਾਡੇ ਇਲਾਕੇ ਦੀ ਸੜਕ ਬਹੁਤ ਖਰਾਬ ਹੈ ਅਤੇ ਤੁਰੰਤ ਮੁਰੰਮਤ ਦੀ ਲੋੜ ਹੈ।',
        'Bengali': 'আমাদের এলাকার রাস্তাটি খারাপভাবে ক্ষতিগ্রস্ত এবং জরুরি মেরামত প্রয়োজন।',
        'Odia': 'ଆମ ଅଞ୍ଚଳରେ ରାସ୍ତା ବହୁତ ଖରାପ ହୋଇଯାଇଛି ଏବଂ ତୁରନ୍ତ ମରାମତି ଆବଶ୍ୟକ |',
        'Assamese': 'আমাৰ অঞ্চলৰ ৰাস্তাটো বেয়াকৈ ক্ষতিগ্ৰস্ত হৈছে আৰু জৰুৰী মেৰামতিৰ প্ৰয়োজন।',
        'Urdu': 'ہمارے علاقے میں سڑک بہت خراب ہے اور فوری مرمت کی ضرورت ہے۔',
        'Konkani': 'आमच्या वाठारांतलो रस्तो चड इबाडला आनी ताची तातडीन दुरुस्ती करपाची गरज आसा.',
        'Manipuri': 'মফম অসিগী লম্বী য়াম্না শোক্লে অমসুং অথুবা মতমদা শেমজীনবগী মথৌ তাই।',
        'Nepali': 'हाम्रो क्षेत्रको सडक निकै बिग्रिएको छ र तत्काल मर्मत गर्नुपर्नेछ।',
        'Bodo': 'जोंनि ओनसोलनि लामाया जोबोद गाज्रि जादों आरो थाबैनो फाहामफिननायनि गोनांथि दं।',
        'Dogri': 'साढ़े इलाके दी सड़क मती खराब ऐ ते इसगी फौरी मरम्मत दी लोड़ ऐ।',
        'Kashmiri': 'سٲنِس علاقَس مَنٛز چھُ سَرٕکھ واریاہ خَراب تہٕ جَلدی مَرَمَتچ ضروٗرَتھ۔',
        'Maithili': 'हमर क्षेत्रक सड़क बहुत बेसी क्षतिग्रस्त अछि आ तत्काल मरम्मतिक आवश्यकता अछि।',
        'Santali': 'ᱟᱞᱮᱭᱟᱜ ᱮᱞᱟᱠᱟ ᱨᱮᱭᱟᱜ ᱥᱚᱲᱚᱠ ᱫᱚ ᱟᱹᱰᱤ ᱵᱟᱹᱲᱤᱡ ᱟᱠᱟᱱᱟ ᱟᱨ ᱩᱥᱟᱹᱨᱟ ᱛᱮ ᱡᱩᱛ ᱨᱮᱭᱟᱜ ᱞᱟᱹᱠᱛᱤ ᱢᱮᱱᱟᱜᱼᱟ᱾',
        'Sindhi': 'اسان جي علائقي ۾ روڊ تمام گهڻو خراب آهي ۽ فوري مرمت جي ضرورت آهي.'
    }
}

# Provide fallback for other categories using a generic string in that language
generic_translations = {
    'English': 'We are facing severe issues regarding this facility.',
    'Hindi': 'हम इस सुविधा के संबंध में गंभीर समस्याओं का सामना कर रहे हैं।',
    'Telugu': 'మేము ఈ సదుపాయానికి సంబంధించి తీవ్రమైన సమస్యలను ఎదుర్కొంటున్నాము.',
    'Tamil': 'இந்த வசதி குறித்து நாங்கள் கடுமையான சிக்கல்களை எதிர்கொள்கிறோம்.',
    'Kannada': 'ಈ ಸೌಲಭ್ಯಕ್ಕೆ ಸಂಬಂಧಿಸಿದಂತೆ ನಾವು ತೀವ್ರ ಸಮಸ್ಯೆಗಳನ್ನು ಎದುರಿಸುತ್ತಿದ್ದೇವೆ.',
    'Malayalam': 'ഈ സൗകര്യവുമായി ബന്ധപ്പെട്ട് ഞങ്ങൾ ഗുരുതരമായ പ്രശ്നങ്ങൾ നേരിടുന്നു.',
    'Marathi': 'या सुविधेबाबत आम्हाला गंभीर समस्यांना तोंड द्यावे लागत आहे.',
    'Gujarati': 'અમે આ સુવિધાને લગતી ગંભીર સમસ્યાઓનો સામનો કરી રહ્યા છીએ.',
    'Punjabi': 'ਅਸੀਂ ਇਸ ਸਹੂलਤ ਬਾਰੇ ਗੰਭੀਰ ਸਮੱਸਿਆਵਾਂ ਦਾ ਸਾਹਮਣਾ ਕਰ ਰਹੇ ਹਾਂ।',
    'Bengali': 'আমরা এই সুবিধা সংক্রান্ত গুরুতর সমস্যার সম্মুখীন হচ্ছি।',
    'Odia': 'ଏହି ସୁବିଧା ସମ୍ବନ୍ଧରେ ଆମେ ଗୁରୁତର ସମସ୍ୟାର ସମ୍ମୁଖୀନ ହେଉଛୁ |',
    'Assamese': 'আমি এই সুবিধাটোৰ সন্দৰ্ভত গুৰুতৰ সমস্যাৰ সন্মুখীন হৈছো।',
    'Urdu': 'ہمیں اس سہولت کے حوالے سے شدید مسائل کا سامنا ہے۔',
    'Konkani': 'ह्या सुविधे विशीं आमकां गंभीर समस्यांचो सामनो करचो पडटा.',
    'Manipuri': 'ফ্যাসিলিতী অসিগী মতাংদা ঐখোয়না চাউরবা খুদোংচাদবশিং থেংনরি।',
    'Nepali': 'हामी यो सुविधा सम्बन्धी गम्भीर समस्याहरू सामना गरिरहेका छौं।',
    'Bodo': 'बे खाबुनि सोमोन्दै जों गोबां जेंना सोगोमनांबोदों।',
    'Dogri': 'असेंगी इस सुविधा गी लेइयै गंभीर मुश्कलां दा सामना करना पौआ करदा ऐ।',
    'Kashmiri': 'اِس سَہوٗلِیَتھ مُتعلِق چھِ أسؠ سَخ مَسئلَن ہُنٛد شِکار۔',
    'Maithili': 'हमरा सभकेँ एहि सुविधाक संबंध मे गंभीर समस्याक सामना करय पड़ि रहल अछि।',
    'Santali': 'ᱱᱚᱣᱟ ᱥᱩᱵᱤᱫᱷᱟ ᱤᱫᱤ ᱠᱟᱛᱮ ᱟᱞᱮ ᱟᱹᱰᱤ ᱢᱟᱨᱟᱝ ᱮᱴᱠᱮᱴᱚᱬᱮ ᱞᱮ ᱥᱟᱢᱟᱝ ᱮᱫᱟ᱾',
    'Sindhi': 'اسان هن سهولت بابت سخت مسئلن کي منهن ڏئي رهيا آهيون.'
}

english_texts = {
    'Roads': "The main road is full of potholes and very dangerous.",
    'Drinking Water': "No water supply for the past 3 days in our area.",
    'Schools': "The primary school roof is leaking during rains.",
    'Healthcare': "Primary health centre has no doctors available in the evening.",
    'Garbage': "Garbage hasn't been collected for a week, it is smelling.",
    'Drainage': "Open drainage is blocked and water is overflowing onto the street.",
    'Street Lights': "Street lights on the main road are not working.",
    'Electricity': "Frequent power cuts happening every day.",
    'Public Transport': "No buses to the nearby town after 6 PM.",
    'Bridges': "The bridge connecting to the next village is damaged.",
    'Government Buildings': "Panchayat office building needs urgent repair.",
    'Parks': "The local park is completely unmaintained and covered in weeds.",
    'Flooding': "Rainwater enters houses due to lack of proper storm drains.",
    'Sanitation': "Public toilets are extremely dirty and unusable.",
    'Bus Stops': "No shelter at the bus stop, hard to stand in rain.",
    'Community Halls': "The community hall lacks chairs and basic facilities.",
    'Anganwadi Centres': "Anganwadi centre is running in a rented damaged room.",
    'Libraries': "Village library has no new books and roof is damaged.",
    'Markets': "The vegetable market has no proper platform or shade."
}

# Load data
villages = []
try:
    with open('assets/datasets/villages/local_villages_directory.csv', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            if row.get('villageNameEnglish') and row.get('subdistrictNameEnglish'):
                villages.append({
                    'village': row['villageNameEnglish'].strip(),
                    'mandal': row['subdistrictNameEnglish'].strip(),
                    'district': row['districtNameEnglish'].strip(),
                    'state': row['stateNameEnglish'].strip()
                })
except Exception as e:
    print(f"Error reading villages: {e}")

schools = []
try:
    with open('assets/datasets/schools/AndhraPradesh_Schools.csv', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            if row.get('school_name') and row.get('latitude') and row.get('longitude'):
                schools.append({
                    'name': row['school_name'].strip(),
                    'lat': row['latitude'].strip(),
                    'lon': row['longitude'].strip(),
                    'village': row['village_name'].strip() if row.get('village_name') else "",
                    'district': row['district_name'].strip() if row.get('district_name') else ""
                })
except Exception as e:
    print(f"Error reading schools: {e}")

hospitals = []
try:
    with open('assets/datasets/hospitals/Hospitals.csv', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            if row.get('Hospital_Name') and row.get('Location_Coordinates'):
                coords = row['Location_Coordinates'].split(',')
                if len(coords) == 2:
                    hospitals.append({
                        'name': row['Hospital_Name'].strip(),
                        'lat': coords[0].strip(),
                        'lon': coords[1].strip(),
                        'district': row.get('District', '').strip()
                    })
except Exception as e:
    print(f"Error reading hospitals: {e}")

# Generating 1000 records
records = []
num_clusters = 150
cluster_metadata = []
for i in range(num_clusters):
    cluster_id = f"CL-{random.randint(1000, 9999)}"
    cat = random.choice(categories)
    v = random.choice(villages) if villages else {'village': 'Test', 'mandal': 'Test', 'district': 'Test', 'state': 'Test'}
    lat, lon = "15.9129", "79.7400"
    if cat == 'Schools' and schools:
        s = random.choice(schools)
        lat, lon = s['lat'], s['lon']
        v['village'] = s['village']
        v['district'] = s['district']
    elif cat == 'Healthcare' and hospitals:
        h = random.choice(hospitals)
        lat, lon = h['lat'], h['lon']
        v['district'] = h['district']
    else:
        if schools:
            s = random.choice(schools)
            try:
                lat = str(float(s['lat']) + random.uniform(-0.05, 0.05))
                lon = str(float(s['lon']) + random.uniform(-0.05, 0.05))
            except:
                pass

    severity = random.choice(severities)
    cluster_metadata.append({
        'cluster_id': cluster_id,
        'category': cat,
        'village_data': v,
        'lat': lat,
        'lon': lon,
        'severity': severity,
        'target_count': random.randint(2, 12),
        'current_count': 0
    })

for i in range(1000):
    c = None
    if random.random() < 0.6: 
        available = [cl for cl in cluster_metadata if cl['current_count'] < cl['target_count']]
        if available:
            c = random.choice(available)
            c['current_count'] += 1

    if c:
        category = c['category']
        v_data = c['village_data']
        lat = c['lat']
        lon = c['lon']
        severity = c['severity']
        cluster_id = c['cluster_id']
    else:
        category = random.choice(categories)
        v_data = random.choice(villages) if villages else {'village': 'V', 'mandal': 'M', 'district': 'D', 'state': 'S'}
        if schools:
            s = random.choice(schools)
            try:
                lat = str(float(s['lat']) + random.uniform(-0.05, 0.05))
                lon = str(float(s['lon']) + random.uniform(-0.05, 0.05))
            except:
                lat, lon = "15.9129", "79.7400"
        else:
            lat, lon = "15.9129", "79.7400"
        severity = random.choice(severities)
        cluster_id = ""

    comp_type_rand = random.random()
    if comp_type_rand < 0.4:
        comp_type = 'Voice'
    elif comp_type_rand < 0.75:
        comp_type = 'Text'
    else:
        comp_type = 'Image'

    lang = random.choice(languages)
    
    if category == 'Roads':
        complaint_text = translations['Roads'].get(lang, english_texts[category])
        translated_text = english_texts[category]
    else:
        if lang == 'English':
            complaint_text = english_texts[category]
            translated_text = complaint_text
        else:
            complaint_text = generic_translations.get(lang, english_texts[category])
            translated_text = english_texts[category]

    sev_map = {'Low': 20, 'Medium': 50, 'High': 80, 'Critical': 100}
    score = sev_map[severity]
    score = min(100, max(0, score + random.randint(-10, 10)))

    days_ago = random.randint(0, 180)
    sub_date = (datetime.now() - timedelta(days=days_ago)).strftime('%Y-%m-%d %H:%M:%S')
    
    projects = {
        'Roads': 'Repair village road',
        'Drinking Water': 'Build new drinking water pipeline',
        'Schools': 'Repair Government School roof',
        'Healthcare': 'Upgrade Primary Health Centre',
        'Garbage': 'Implement solid waste management',
        'Drainage': 'Construct RCC drainage',
        'Street Lights': 'Install LED street lights',
        'Electricity': 'Install new transformer',
        'Public Transport': 'Introduce new bus route',
        'Bridges': 'Repair bridge',
        'Government Buildings': 'Renovate Panchayat building',
        'Parks': 'Develop community park',
        'Flooding': 'Construct storm water drains',
        'Sanitation': 'Build community toilets',
        'Bus Stops': 'Construct bus shelter',
        'Community Halls': 'Upgrade community hall facilities',
        'Anganwadi Centres': 'Construct new Anganwadi building',
        'Libraries': 'Supply new books and repair roof',
        'Markets': 'Build vegetable market platform'
    }

    records.append({
        'complaint_id': f"CMP-{uuid.uuid4().hex[:8].upper()}",
        'citizen_name': generate_indian_name(),
        'phone_number': generate_phone(),
        'language': lang,
        'complaint_type': comp_type,
        'category': category,
        'complaint_text': complaint_text,
        'translated_text': translated_text,
        'village': v_data.get('village', ''),
        'mandal': v_data.get('mandal', ''),
        'district': v_data.get('district', ''),
        'state': v_data.get('state', 'Andhra Pradesh'),
        'latitude': lat,
        'longitude': lon,
        'submission_date': sub_date,
        'severity': severity,
        'status': random.choice(statuses),
        'image_available': 'Yes' if comp_type == 'Image' else 'No',
        'audio_available': 'Yes' if comp_type == 'Voice' else 'No',
        'duplicate_cluster': cluster_id,
        'duplicate_count': 1, 
        'ai_priority_score': score,
        'recommended_project': projects.get(category, 'General improvement project'),
        'estimated_people_affected': random.randint(20, 10000)
    })

# Update duplicate counts and scores
cluster_counts = {}
for r in records:
    if r['duplicate_cluster']:
        cluster_counts[r['duplicate_cluster']] = cluster_counts.get(r['duplicate_cluster'], 0) + 1

for r in records:
    if r['duplicate_cluster']:
        c = cluster_counts[r['duplicate_cluster']]
        r['duplicate_count'] = c
        r['ai_priority_score'] = min(100, r['ai_priority_score'] + c * 2)

# Save to CSV
output_path = r"C:\Users\jahna\.gemini\antigravity-ide\brain\c7c6ed5e-99e8-4d55-ad7e-aaa5a6a68243\sample_complaints.csv"
with open(output_path, 'w', newline='', encoding='utf-8') as f:
    writer = csv.DictWriter(f, fieldnames=records[0].keys())
    writer.writeheader()
    writer.writerows(records)

print("Generated 1000 records successfully!")
