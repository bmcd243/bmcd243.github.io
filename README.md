# Ben McDowell's Personal Website

This is the repository for my personal website, built with Jekyll and hosted on GitHub Pages.

## Blog

Posts live in `_posts/` (published) and `_drafts/` (unpublished). The Blog link in the navigation, and the blog entries in the home page's "Research and Writing" list, only appear once `_posts/` has at least one post.

### Writing a draft

Create `_drafts/my-post-title.md`. Drafts have no date in the filename. Front matter:

```yaml
---
title: "Post title"
description: "One-line summary, used on the blog list, in search results, the RSS feed and link previews."
tags: [post-training, grpo]
series: "Imperfect traces"   # optional: groups posts; each post shows the others in the series
series_part: 1               # optional: order within the series
math: true                   # optional: loads KaTeX for $$...$$ maths
og_image: /assets/images/blog/my-card.png   # optional preview image (1200x630); falls back to the site image
og_image_alt: "What the image shows"
last_updated: 2026-12-18     # optional; defaults to the newest changelog date
changelog:                   # optional, newest first; shown under the title
  - date: 2026-12-18
    note: "First version."
---
```

Writing features:

- **Maths:** with `math: true`, write `$$x^2$$` inside a sentence for inline maths, or put `$$ ... $$` on its own lines for display maths.
- **Code:** fenced blocks with a language, e.g. ```` ```python ````, are highlighted by Rouge.
- **Footnotes:** `text[^1]`, then `[^1]: The note.` anywhere in the post.
- **Figures with captions:** put images in `assets/images/blog/`, then
  `{% raw %}{% include figure.html src="/assets/images/blog/plot.png" alt="Accuracy vs noise rate" caption="Caption, *Markdown* allowed." %}{% endraw %}`
- **Table of contents:** a list item `* TOC` followed by `{:toc}` on the next line. Mark headings to leave out with `{: .no_toc }`.
- **Task lists:** `- [ ] item` and `- [x] done`.

### Previewing locally

```bash
bundle exec jekyll serve --drafts --livereload
```

Then visit http://localhost:4000/blog/. `--drafts` includes `_drafts/`, dated by the file's modification time. Without it you see exactly what will be published.

### Publishing a draft

1. Check for anything unfinished: `grep -n "TODO" _drafts/my-post-title.md`
2. Move it into `_posts/` with the publish date in the filename. The date sets the post's date and order, and the rest becomes the URL (`/blog/my-post-title/`):
   ```bash
   git mv _drafts/my-post-title.md _posts/2026-12-20-my-post-title.md
   ```
   (Use plain `mv` if the draft was never committed.)
3. Set the first `changelog` date to the publish date, if the post has a changelog.
4. Preview without `--drafts`, then commit and push to `main`. The GitHub Actions workflow builds and deploys the site.

To update a published post later, edit it in `_posts/` (keep the filename, so the URL doesn't change) and add a new entry at the top of its `changelog`.

The RSS feed is generated at `/feed.xml` by `jekyll-feed`.

## Projects

Research projects are listed in `_data/projects.yml`. The Projects page shows them all. The home page merges them with blog posts, newest first, using each project's `date`.

## Running the Site Locally

### First-time setup:

1. Install a Ruby version manager (recommended to avoid permission issues):

```bash
# Install Homebrew if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install rbenv
brew install rbenv

# Set up rbenv
echo 'eval "$(rbenv init -)"' >> ~/.zshrc
source ~/.zshrc

# Install Ruby
rbenv install 3.2.2
rbenv global 3.2.2
```

2. Install Jekyll and Bundler:

```bash
gem install jekyll bundler
```

3. Install dependencies:

```bash
bundle install
```

### Running the development server:

```bash
bundle exec jekyll serve
```

Then visit http://localhost:4000 in your browser.

To automatically reload when files change:

```bash
bundle exec jekyll serve --livereload
```

## File Structure

- `_posts/`: Published blog posts
- `_drafts/`: Unpublished drafts (shown with `--drafts`)
- `_data/projects.yml`: Research projects (Projects page and home page)
- `_layouts/`: Contains layout templates
- `_includes/`: Contains reusable components
- `assets/`: Contains static files like images, CSS, etc.
- `_config.yml`: Site configuration
- `index.html`: Homepage
- Other directories are for specific sections of the site (research, media, blog)

## Media Shelf

The media shelf page (`/media/`) is generated from `_data/media_shelf.yml`, grouped by topic (`post-training`, `world-models`, `robotics`, `big-picture`, `following`). Add an item with:

```bash
ruby scripts/add_media_item.rb --section post-training --type Article --title "Title" --url "https://..."
```

Note: the script rewrites the YAML file, which drops its comments.

## SEO files

- `sitemap.xml` and `robots.txt` are Liquid templates at the repo root. The sitemap's `lastmod` dates come from `_data/page_updates.yml`, which `scripts/generate_navigation_data.rb` regenerates from git history on every deploy (run it locally to refresh dates when previewing).
- Per-page `description:` front matter sets the meta description and social preview text; otherwise `_config.yml`'s `description` is used.
