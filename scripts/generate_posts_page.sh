#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# Set paths relative to the script location
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
PROJECT_ROOT=$(dirname "$SCRIPT_DIR")
POSTS_DIR="$PROJECT_ROOT/content/posts"
POSTS_MD_PATH="$PROJECT_ROOT/content/posts.md"

# Temp file to hold post metadata
METADATA_FILE=$(mktemp)

# Cleanup temporary files on script exit
trap 'rm -f "$METADATA_FILE"' EXIT

# Find all .mdx files and extract metadata
# Format: publishDate;slug;title
find "$POSTS_DIR" -type f -name '*.mdx' | while IFS= read -r post_file; do
    frontmatter=$(sed -n '/^---$/,/^---$/p' "$post_file")
    
    publishDate=$(echo "$frontmatter" | grep '^publishDate:' | sed -e 's/publishDate: *//' -e 's/"//g')
    title=$(echo "$frontmatter" | grep '^title:' | sed -e 's/title: *//' -e 's/"//g' -e "s/'//g")
    slug=$(basename "$post_file" .mdx)

    if [ -n "$publishDate" ] && [ -n "$title" ]; then
        echo "$publishDate;$slug;$title" >> "$METADATA_FILE"
    fi
done

# Start with a clean file
> "$POSTS_MD_PATH"
echo "# All Posts" >> "$POSTS_MD_PATH"
echo "" >> "$POSTS_MD_PATH"

# Sort posts by date and append to the markdown file
sort -t ';' -k1,1r "$METADATA_FILE" | while IFS=';' read -r publishDate slug title; do
    date_only=$(echo "$publishDate" | cut -d' ' -f1)
    echo "- [$title](./posts/$slug.html) - $date_only" >> "$POSTS_MD_PATH"
done

echo "Successfully updated $POSTS_MD_PATH from local files."

