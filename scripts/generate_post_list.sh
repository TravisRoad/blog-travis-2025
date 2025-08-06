#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# Set paths relative to the script location
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
PROJECT_ROOT=$(dirname "$SCRIPT_DIR")
POSTS_DIR="$PROJECT_ROOT/content/posts"
INDEX_MD_PATH="$PROJECT_ROOT/content/index.md"

# Temp file to hold post metadata
METADATA_FILE=$(mktemp)

# Cleanup temporary files on script exit
trap 'rm -f "$METADATA_FILE"' EXIT

# Find all .mdx files and extract metadata
# Format: publishDate;star_status;slug;title
find "$POSTS_DIR" -type f -name '*.mdx' | while IFS= read -r post_file; do
    # Grep for the frontmatter block
    frontmatter=$(sed -n '/^---$/,/^---$/p' "$post_file")
    
    # Extract fields using grep and sed
    publishDate=$(echo "$frontmatter" | grep '^publishDate:' | sed -e 's/publishDate: *//' -e 's/"//g')
    star_status=$(echo "$frontmatter" | grep '^star:' | sed 's/star: *//')
    title=$(echo "$frontmatter" | grep '^title:' | sed -e 's/title: *//' -e 's/"//g' -e "s/'//g")
    slug=$(basename "$post_file" .mdx)

    # Default star status to false if not present
    [ -z "$star_status" ] && star_status="false"

    # Write to metadata file if date and title exist
    if [ -n "$publishDate" ] && [ -n "$title" ]; then
        echo "$publishDate;$star_status;$slug;$title" >> "$METADATA_FILE"
    fi
done

# Generate recent posts list (top 8)
RECENT_POSTS_MD=$(mktemp)
sort -t ';' -k1,1r "$METADATA_FILE" | head -n 8 | while IFS=';' read -r publishDate star_status slug title; do
    date_only=$(echo $publishDate | cut -d' ' -f1)
    echo "- [$title](./posts/$slug.html) - $date_only" >> "$RECENT_POSTS_MD"
done

# Generate stared posts list
STARED_POSTS_MD=$(mktemp)
grep ';true;' "$METADATA_FILE" | sort -t ';' -k1,1r | while IFS=';' read -r publishDate star_status slug title; do
    date_only=$(echo $publishDate | cut -d' ' -f1)
    echo "- [$title](./posts/$slug.html) - $date_only" >> "$STARED_POSTS_MD"
done


echo "Updating index.md with post lists..."
# Use a different temp file for the final output
NEW_INDEX_MD=$(mktemp)
awk -v recent_file="$RECENT_POSTS_MD" -v stared_file="$STARED_POSTS_MD" '
/<!-- RECENT_POSTS -->/ {
    while ((getline line < recent_file) > 0) { print line }
    close(recent_file)
    next
}
/<!-- STARED_POSTS -->/ {
    while ((getline line < stared_file) > 0) { print line }
    close(stared_file)
    next
}
{ print }
' "$INDEX_MD_PATH" > "$NEW_INDEX_MD"

mv "$NEW_INDEX_MD" "$INDEX_MD_PATH"

# Cleanup other temp files created by awk section
rm -f "$RECENT_POSTS_MD" "$STARED_POSTS_MD"

echo "Successfully updated $INDEX_MD_PATH from local files."

