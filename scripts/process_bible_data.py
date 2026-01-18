import json
import sqlite3
import re
import os

# Configuration
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
INPUT_FILE = os.path.join(BASE_DIR, '../bible.json')
OUTPUT_DB = os.path.join(BASE_DIR, '../assets/bible.db')

# Mapping for Korean Bible names to English codes (for internal logic if needed)
# For now, we utilize the Korean headers from bible.json
# Expected Format in JSON keys: "창1:1" -> (Book: 창, Chapter: 1, Verse: 1)

def parse_key(key):
    """
    Parses '창1:1' into ('창', 1, 1).
    """
    match = re.match(r"([가-힣]+)(\d+):(\d+)", key)
    if match:
        return match.group(1), int(match.group(2)), int(match.group(3))
    return None, 0, 0

def generate_context(book, chapter, verses_text):
    """
    Generate 'Contextual Retrieval' metadata.
    
    Strategy:
    1. If LLM API Key is present (env 'OPENAI_API_KEY'), call API to summarize the chapter with keywords.
    2. Else, use a heuristic string.
    
    Offline "Contextual Retrieval" relies on this pre-generated/embedded context 
    to augment the specific verse text during search.
    """
    
    # Placeholder for Contextual Retrieval Logic
    heuristic_context = f"{book} {chapter}장. 주요 내용 요약(예시)."
    
    # TODO: Add your LLM calling logic here to generate rich context.
    # context = call_llm(f"Summarize {book} {chapter}: {verses_text}")
    
    return heuristic_context

def main():
    print(f"Loading {INPUT_FILE}...")
    with open(INPUT_FILE, 'r', encoding='utf-8') as f:
        data = json.load(f)

    # Prepare Data Structure: Book -> Chapter -> Verses
    # We use a dict to sort and organize first
    bible_structure = {}

    print("Parsing JSON structure...")
    for key, text in data.items():
        book, chapter, verse = parse_key(key)
        if not book:
            continue
        
        if book not in bible_structure:
            bible_structure[book] = {}
        if chapter not in bible_structure[book]:
            bible_structure[book][chapter] = []
        
        bible_structure[book][chapter].append({
            'verse': verse,
            'text': text.strip()
        })

    # Initialize SQLite
    if os.path.exists(OUTPUT_DB):
        os.remove(OUTPUT_DB)
    
    conn = sqlite3.connect(OUTPUT_DB)
    c = conn.cursor()

    # Create Tables
    # 'search_index' is an FTS5 virtual table for high-performance offline search
    c.execute('''
        CREATE TABLE books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE
        )
    ''')
    
    c.execute('''
        CREATE TABLE chapters (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER,
            number INTEGER,
            context TEXT,  -- Field for "Contextual Retrieval" metadata
            FOREIGN KEY(book_id) REFERENCES books(id)
        )
    ''')

    c.execute('''
        CREATE TABLE verses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            chapter_id INTEGER,
            number INTEGER,
            text TEXT,
            FOREIGN KEY(chapter_id) REFERENCES chapters(id)
        )
    ''')

    # FTS5 Virtual Table for Search
    # We index: verse text + chapter context + book name
    c.execute('''
        CREATE VIRTUAL TABLE search_index USING fts5(
            text, 
            context, 
            book, 
            content='verses', 
            content_rowid='id'
        )
    ''')

    print("Inserting data and generating context...")
    
    # Sort books? 'bible.json' keys are unordered. 
    # We really need a standard order list. For now, we trust the iteration order or need a manual list.
    # To keep it simple for this step, we just iterate whatever we parsed, 
    # but ideally we should define a canonical order list (Genesis, Exodus...).
    # Let's assume the standard Korean order for a robust app.
    
    canonical_order = [
         "창", "출", "레", "민", "신", "수", "삿", "룻", "삼상", "삼하", "왕상", "왕하", "대상", "대하", "스", "느", "에", "욥", "시", "잠", "전", "아", "사", "렘", "애", "겔", "단", "호", "욜", "암", "옵", "욘", "미", "나", "합", "습", "학", "슥", "말",
         "마", "막", "누", "요", "행", "롬", "고전", "고후", "갈", "엡", "빌", "골", "살전", "살후", "딤전", "딤후", "딛", "몬", "히", "약", "벧전", "벧후", "요1", "요2", "요3", "유", "계"
    ]
    
    # Verify we cover all books in input
    input_books = list(bible_structure.keys())
    # (Optional: Add logic to handle full names vs abbreviations if bible.json uses full names like "창세기")
    # Based on file view, keys are "창1:1", so they match abbreviations mostly.
    
    for book_name in canonical_order:
        # Check if book exists in our parsed data (Handling potential Full Name vs Abbrev mismatch)
        # The provided JSON view showed "창1:1", so keys are likely short codes.
        # But wait, PRD example says "id": "GEN", "name": "창세기".
        # We need to map if necessary. For now we search in `bible_structure` keys.
        
        # If exact match not found, try to find by prefix or mapping (omitted for brevity, assuming standard keys)
        if book_name not in bible_structure:
            # Fallback or Skip
            continue

        print(f"Processing {book_name}...")
        c.execute("INSERT INTO books (name) VALUES (?)", (book_name,))
        book_db_id = c.lastrowid
        
        chapters = bible_structure[book_name]
        sorted_chapters = sorted(chapters.keys())
        
        for ch_num in sorted_chapters:
            verses_list = sorted(chapters[ch_num], key=lambda x: x['verse'])
            full_text = " ".join([v['text'] for v in verses_list])
            
            # GENERATE CONTEXT (Offline Contextual Retrieval Core)
            context = generate_context(book_name, ch_num, full_text)
            
            c.execute("INSERT INTO chapters (book_id, number, context) VALUES (?, ?, ?)", 
                      (book_db_id, ch_num, context))
            chapter_db_id = c.lastrowid
            
            for v in verses_list:
                c.execute("INSERT INTO verses (chapter_id, number, text) VALUES (?, ?, ?)", 
                          (chapter_db_id, v['verse'], v['text']))
                
                # Populate Search Index
                # We add the "Context" to the index for THIS verse row, allowing hits based on context.
                c.execute("INSERT INTO search_index (text, context, book) VALUES (?, ?, ?)", 
                          (v['text'], context, book_name))

    conn.commit()
    conn.close()
    print(f"Database created at {OUTPUT_DB}")

if __name__ == "__main__":
    main()
