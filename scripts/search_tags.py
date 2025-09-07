#!/usr/bin/env python3
"""
Search course content by tags from .tags-finder.yaml files
"""

import os
import yaml
import argparse
from pathlib import Path


def find_tag_files(root_dir="course"):
    """Find all .tags-finder.yaml files in the course directory"""
    tag_files = []
    for root, dirs, files in os.walk(root_dir):
        if ".tags-finder.yaml" in files:
            tag_files.append(Path(root) / ".tags-finder.yaml")
    return tag_files


def load_tags(tag_file):
    """Load tags from a .tags-finder.yaml file"""
    try:
        with open(tag_file, 'r') as f:
            return yaml.safe_load(f)
    except Exception as e:
        print(f"Error loading {tag_file}: {e}")
        return {}


def search_by_tag(tag_query, root_dir="course"):
    """Search for content matching tag query"""
    tag_files = find_tag_files(root_dir)
    matches = []
    
    for tag_file in tag_files:
        tags_data = load_tags(tag_file)
        if not tags_data:
            continue
            
        # Simple tag matching (can be enhanced)
        tags_finder = tags_data.get('tags-finder', [])
        topics = tags_data.get('topics', [])
        all_tags = tags_finder + topics
        
        if any(tag_query.lower() in str(tag).lower() for tag in all_tags):
            matches.append({
                'path': tag_file.parent,
                'tags': tags_data
            })
    
    return matches


def main():
    parser = argparse.ArgumentParser(description='Search course content by tags')
    parser.add_argument('tag', help='Tag to search for')
    parser.add_argument('--dir', default='course', help='Directory to search')
    
    args = parser.parse_args()
    
    matches = search_by_tag(args.tag, args.dir)
    
    if matches:
        print(f"Found {len(matches)} matches for '{args.tag}':")
        for match in matches:
            print(f"  - {match['path']}")
    else:
        print(f"No matches found for '{args.tag}'")


if __name__ == "__main__":
    main() 