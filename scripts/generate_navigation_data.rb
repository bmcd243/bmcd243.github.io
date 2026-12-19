#!/usr/bin/env ruby

require 'date'
require 'fileutils'
require 'open3'
require 'yaml'

repo_root = File.expand_path('..', __dir__)
navigation_output_path = File.join(repo_root, '_data', 'navigation.yml')
page_updates_output_path = File.join(repo_root, '_data', 'page_updates.yml')

nav_items = [
  { 'label' => 'Home', 'url' => '/', 'active_key' => 'home_active', 'path' => 'index.html' },
  { 'label' => 'Blog', 'url' => '/blog/', 'active_key' => 'blog_active', 'path' => 'blog/index.html' },
  { 'label' => 'Projects', 'url' => '/research/', 'active_key' => 'research_active', 'path' => 'research/index.html' },
  { 'label' => 'Media Shelf', 'url' => '/media/', 'active_key' => 'media_active', 'path' => 'media/index.html' },
  { 'label' => 'CV', 'url' => '/assets/cv.pdf', 'active_key' => 'cv_active', 'path' => 'assets/cv.pdf', 'target' => '_blank' }
]

# Content a page renders from other files. A change to any of these counts
# as an update to the page.
PAGE_DEPENDENCIES = {
  'index.html' => ['_data/projects.yml', '_includes/latest-work.html', '_includes/project-card.html', '_posts'],
  'research/index.html' => ['_data/projects.yml', '_includes/featured-projects.html', '_includes/project-card.html'],
  'blog/index.html' => ['_posts'],
  'media/index.html' => ['_data/media_shelf.yml']
}.freeze

def last_commit_date(repo_root, *relative_paths)
  stdout, status = Open3.capture2('git', '-C', repo_root, 'log', '-1', '--format=%cs', '--', *relative_paths)
  return nil unless status.success?

  text = stdout.strip
  return nil if text.empty?

  Date.strptime(text, '%Y-%m-%d')
end

# Every page Jekyll publishes: tracked .html/.md files that start with front
# matter, skipping underscore folders (except _posts) and _config.yml excludes.
config = YAML.safe_load(File.read(File.join(repo_root, '_config.yml')), permitted_classes: [], aliases: false) || {}
excluded = Array(config['exclude']).map { |entry| entry.to_s.chomp('/') }

tracked_page_paths = `git -C "#{repo_root}" ls-files '*.html' '*.md'`.split("\n").select do |path|
  next false if path.start_with?('_') && !path.start_with?('_posts/')
  next false if excluded.any? { |entry| path == entry || path.start_with?("#{entry}/") }

  File.foreach(File.join(repo_root, path)).first.to_s.strip == '---'
end

navigation = nav_items
page_updates = tracked_page_paths.each_with_object({}) do |path, updates|
  date = last_commit_date(repo_root, path, *PAGE_DEPENDENCIES.fetch(path, []))
  updates[path] = date.strftime('%Y-%m-%d') if date
end

FileUtils.mkdir_p(File.dirname(navigation_output_path))
File.write(navigation_output_path, navigation.to_yaml)
File.write(page_updates_output_path, page_updates.to_yaml)

puts "Wrote #{navigation_output_path} and #{page_updates_output_path}"