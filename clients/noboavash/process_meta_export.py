#!/usr/bin/env python3
"""
Process Meta Business Suite Export
Handles the specific CSV format from Meta Business Suite
"""

import csv
import json
from pathlib import Path
from collections import defaultdict
from datetime import datetime

def clean_value(val):
    """Clean and convert values"""
    if not val or val == 'N/A':
        return 0
    try:
        return int(val.replace(',', ''))
    except:
        return 0

def calculate_engagement_rate(reach, engagement):
    """Calculate engagement rate"""
    if reach == 0:
        return 0.0
    return round((engagement / reach) * 100, 2)

def categorize_post_type(post_type, duration):
    """Categorize post format"""
    if not post_type or post_type == 'N/A':
        return 'unknown'
    post_type = post_type.lower()
    
    if 'reel' in post_type:
        return 'reel'
    elif 'video' in post_type:
        if duration and int(duration) < 60:
            return 'short_video'
        return 'video'
    elif 'photo' in post_type:
        return 'photo'
    else:
        return post_type

def extract_topic(title, description):
    """Extract topic from title/description - simplified keyword matching"""
    text = f"{title} {description}".lower()
    
    # Keywords to topics mapping
    if any(word in text for word in ['dropping', 'discount', '%', 'offer']):
        return 'promotion'
    elif any(word in text for word in ['review', 'customer', 'client']):
        return 'testimonial'
    elif any(word in text for word in ['ফাল্গুন', 'বসন্ত', 'basonto']):
        return 'seasonal'
    elif any(word in text for word in ['new', 'নতুন', 'আসছে']):
        return 'new_collection'
    elif any(word in text for word in ['রঙ', 'color', 'colour']):
        return 'color_showcase'
    elif 'happy' in text or 'bijoy' in text or 'victory' in text:
        return 'occasion'
    else:
        return 'product_showcase'

print("🔍 Processing Meta Business Suite Export...")
print()

# Paths
raw_file = Path("data/raw/posts_performance.csv")
output_dir = Path("data/processed")
output_dir.mkdir(parents=True, exist_ok=True)

# Read and process
posts = []
format_stats = defaultdict(lambda: {'count': 0, 'total_reach': 0, 'total_engagement': 0})
topic_stats = defaultdict(lambda: {'count': 0, 'total_reach': 0, 'total_engagement': 0})

with open(raw_file, 'r', encoding='utf-8-sig') as f:
    reader = csv.DictReader(f)
    
    for row in reader:
        # Extract and clean data
        reach = clean_value(row.get('Reach', 0))
        engagement = clean_value(row.get('Reactions, comments and shares', 0))
        reactions = clean_value(row.get('Reactions', 0))
        comments = clean_value(row.get('Comments', 0))
        shares = clean_value(row.get('Shares', 0))
        views = clean_value(row.get('Views', 0))
        clicks = clean_value(row.get('Total clicks', 0))
        duration = clean_value(row.get('Duration (sec)', 0))
        
        # Skip if no reach (not a real post)
        if reach == 0:
            continue
        
        # Categorize
        post_format = categorize_post_type(row.get('Post type', ''), duration)
        topic = extract_topic(row.get('Title', ''), row.get('Description', ''))
        
        # Calculate metrics
        eng_rate = calculate_engagement_rate(reach, engagement)
        
        # Create processed row
        post = {
            'publish_time': row.get('Publish time', ''),
            'post_type': post_format,
            'topic': topic,
            'title_snippet': row.get('Title', '')[:50] if row.get('Title') else 'N/A',
            'reach': reach,
            'views': views,
            'engagement': engagement,
            'reactions': reactions,
            'comments': comments,
            'shares': shares,
            'clicks': clicks,
            'engagement_rate': eng_rate,
            'duration_sec': duration,
            'permalink': row.get('Permalink', '')
        }
        
        posts.append(post)
        
        # Aggregate stats
        format_stats[post_format]['count'] += 1
        format_stats[post_format]['total_reach'] += reach
        format_stats[post_format]['total_engagement'] += engagement
        
        topic_stats[topic]['count'] += 1
        topic_stats[topic]['total_reach'] += reach
        topic_stats[topic]['total_engagement'] += engagement

print(f"✅ Processed {len(posts)} valid posts\n")

# Sort by engagement rate
posts_sorted = sorted(posts, key=lambda x: x['engagement_rate'], reverse=True)

# Save processed data
with open(output_dir / 'posts_analyzed.csv', 'w', encoding='utf-8', newline='') as f:
    if posts:
        writer = csv.DictWriter(f, fieldnames=posts[0].keys())
        writer.writeheader()
        writer.writerows(posts_sorted)

# Save top performers
top_10 = posts_sorted[:10]
with open(output_dir / 'top_performers.csv', 'w', encoding='utf-8', newline='') as f:
    if top_10:
        writer = csv.DictWriter(f, fieldnames=top_10[0].keys())
        writer.writeheader()
        writer.writerows(top_10)

# Generate insights report
report = []
report.append("# Noboavash Meta Analytics Report\n")
report.append(f"**Generated:** {datetime.now().strftime('%Y-%m-%d %H:%M')}\n")
report.append(f"**Period:** {len(posts)} posts analyzed\n\n")

# Overall stats
total_reach = sum(p['reach'] for p in posts)
total_engagement = sum(p['engagement'] for p in posts)
avg_eng_rate = calculate_engagement_rate(total_reach, total_engagement)

report.append("## 📊 Overall Performance\n\n")
report.append(f"- **Total Posts:** {len(posts)}\n")
report.append(f"- **Total Reach:** {total_reach:,}\n")
report.append(f"- **Total Engagement:** {total_engagement:,}\n")
report.append(f"- **Average Engagement Rate:** {avg_eng_rate}%\n\n")

# Format performance
report.append("## 🎨 Performance by Format\n\n")
report.append("| Format | Posts | Avg Eng Rate | Total Reach |\n")
report.append("|--------|-------|--------------|-------------|\n")

for fmt in sorted(format_stats.items(), 
                  key=lambda x: calculate_engagement_rate(x[1]['total_reach'], x[1]['total_engagement']), 
                  reverse=True):
    name = fmt[0]
    stats = fmt[1]
    avg_rate = calculate_engagement_rate(stats['total_reach'], stats['total_engagement'])
    report.append(f"| {name.title()} | {stats['count']} | {avg_rate}% | {stats['total_reach']:,} |\n")

# Topic performance
report.append("\n## 📝 Performance by Topic\n\n")
report.append("| Topic | Posts | Avg Eng Rate | Total Reach |\n")
report.append("|-------|-------|--------------|-------------|\n")

for topic in sorted(topic_stats.items(),
                    key=lambda x: calculate_engagement_rate(x[1]['total_reach'], x[1]['total_engagement']),
                    reverse=True):
    name = topic[0]
    stats = topic[1]
    avg_rate = calculate_engagement_rate(stats['total_reach'], stats['total_engagement'])
    report.append(f"| {name.replace('_', ' ').title()} | {stats['count']} | {avg_rate}% | {stats['total_reach']:,} |\n")

# Top posts
report.append("\n## 🏆 Top 5 Performing Posts\n\n")
for i, post in enumerate(top_10[:5], 1):
    report.append(f"### {i}. {post['title_snippet']}\n\n")
    report.append(f"- **Date:** {post['publish_time']}\n")
    report.append(f"- **Format:** {post['post_type'].title()}\n")
    report.append(f"- **Topic:** {post['topic'].replace('_', ' ').title()}\n")
    report.append(f"- **Reach:** {post['reach']:,}\n")
    report.append(f"- **Engagement Rate:** {post['engagement_rate']}%\n")
    report.append(f"- **Reactions:** {post['reactions']} | Comments: {post['comments']} | Shares: {post['shares']}\n\n")

# Recommendations
report.append("## 💡 Key Insights & Recommendations\n\n")

# Best format
best_format = max(format_stats.items(), 
                 key=lambda x: calculate_engagement_rate(x[1]['total_reach'], x[1]['total_engagement']))
report.append(f"1. **{best_format[0].title()}s perform best** - Average {calculate_engagement_rate(best_format[1]['total_reach'], best_format[1]['total_engagement'])}% engagement\n")

# Best topic
best_topic = max(topic_stats.items(),
                key=lambda x: calculate_engagement_rate(x[1]['total_reach'], x[1]['total_engagement']))
report.append(f"2. **{best_topic[0].replace('_', ' ').title()} content resonates most** - {calculate_engagement_rate(best_topic[1]['total_reach'], best_topic[1]['total_engagement'])}% engagement\n")

# High engagement posts
high_eng_posts = [p for p in posts if p['engagement_rate'] > avg_eng_rate * 1.5]
if high_eng_posts:
    report.append(f"3. **{len(high_eng_posts)} posts significantly outperformed average** - Study these for patterns\n")

# Save report
with open(output_dir / 'insights_report.md', 'w', encoding='utf-8') as f:
    f.write(''.join(report))

print("="*60)
print("📊 META ANALYTICS SUMMARY")
print("="*60)
print(f"\n📈 Overall Engagement Rate: {avg_eng_rate}%")
print(f"🏆 Best Format: {best_format[0].title()} ({calculate_engagement_rate(best_format[1]['total_reach'], best_format[1]['total_engagement'])}%)")
print(f"🎯 Best Topic: {best_topic[0].replace('_', ' ').title()} ({calculate_engagement_rate(best_topic[1]['total_reach'], best_topic[1]['total_engagement'])}%)")
print("\n" + "="*60)
print("✅ Files Generated:")
print("   📄 data/processed/posts_analyzed.csv")
print("   🏆 data/processed/top_performers.csv")
print("   📊 data/processed/insights_report.md")
print("="*60)
