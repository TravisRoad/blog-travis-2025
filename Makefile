# 目录定义
SRC_DIR = content
ASSETS_SRC_DIR = assets
TEMPLATES_DIR = templates
SCRIPTS_DIR = scripts
DST_DIR = build
CSS_DST_DIR = $(DST_DIR)/assets/css
IMG_DST_DIR = $(DST_DIR)/assets/img
JS_DST_DIR = $(DST_DIR)/assets/js
CSS_SRC_DIR = $(ASSETS_SRC_DIR)/css

# Tailwind CSS
TAILWIND_CSS_INPUT = $(CSS_SRC_DIR)/input.css
TAILWIND_CSS_OUTPUT = $(CSS_SRC_DIR)/style.css

# 文件列表
MD_FILES = $(shell find $(SRC_DIR)/posts -type f -name '*.mdx')
HTML_FILES = $(patsubst $(SRC_DIR)/posts/%.mdx, $(DST_DIR)/posts/%.html, $(MD_FILES))
STATIC_CSS_FILES = $(wildcard $(ASSETS_SRC_DIR)/css/*.css)
STATIC_IMG_FILES = $(wildcard $(ASSETS_SRC_DIR)/img/*)
STATIC_JS_FILES = $(wildcard $(ASSETS_SRC_DIR)/js/*.js)

# Pandoc 模板
DEFAULT_TEMPLATE = $(TEMPLATES_DIR)/default.html
POST_TEMPLATE = $(TEMPLATES_DIR)/post.html

INDEX_HTML = $(DST_DIR)/index.html
POSTS_HTML = $(DST_DIR)/posts.html

all: $(INDEX_HTML) $(POSTS_HTML) html css assets

$(INDEX_HTML): $(SRC_DIR)/index.md $(DEFAULT_TEMPLATE)
	@mkdir -p $(@D)
	pandoc \
		--from markdown_github+smart+yaml_metadata_block+auto_identifiers \
		--to html \
		--standalone \
		--template $(DEFAULT_TEMPLATE) \
		-o $@ $<

$(POSTS_HTML): $(SRC_DIR)/posts.md $(DEFAULT_TEMPLATE)
	@mkdir -p $(@D)
	pandoc \
		--from markdown_github+smart+yaml_metadata_block+auto_identifiers \
		--to html \
		--standalone \
		--template $(DEFAULT_TEMPLATE) \
		-o $@ $<


html: $(HTML_FILES)

$(DST_DIR)/posts/%.html: $(SRC_DIR)/posts/%.mdx $(POST_TEMPLATE)
	@mkdir -p $(@D)
	pandoc \
		--from markdown_github+smart+yaml_metadata_block+auto_identifiers \
		--to html \
		--standalone \
		--template $(POST_TEMPLATE) \
		-o $@ $<

css: $(CSS_DST_DIR)/style.css

watch-css:
	pnpm exec tailwindcss -i $(TAILWIND_CSS_INPUT) -o $(CSS_DST_DIR)/style.css --watch

$(CSS_DST_DIR)/style.css: $(TAILWIND_CSS_INPUT)
	@mkdir -p $(@D)
	pnpm exec tailwindcss -i $< -o $@ --minify

assets:
	@mkdir -p $(IMG_DST_DIR)
	@mkdir -p $(JS_DST_DIR)
	cp -r $(ASSETS_SRC_DIR)/img/* $(IMG_DST_DIR)
	cp -r $(ASSETS_SRC_DIR)/js/* $(JS_DST_DIR)


clean:
	rm -rf $(DST_DIR)

watch: watch-css
