require "json"
require "yaml"

Dir.chdir(File.expand_path("..", __dir__))

def read(path)
  JSON.parse(File.read(path))
end

plugin = read("plugin.json")
raise "Missing plugin version" if plugin.fetch("version").empty?
raise "Unexpected plugin name" unless plugin.fetch("name") == "haoman"

%w[.claude-plugin .codex-plugin .cursor-plugin].each do |dir|
  manifest = read("#{dir}/plugin.json")
  %w[name version].each do |key|
    raise "#{dir} has inconsistent #{key}" unless manifest.fetch(key) == plugin.fetch(key)
  end
  raise "Missing skills directory" unless File.directory?(manifest.fetch("skills", "skills"))
  read(manifest["mcpServers"]) if manifest.key?("mcpServers")
end

%w[.agents/plugins .claude-plugin .cursor-plugin].each do |dir|
  entry = read("#{dir}/marketplace.json").fetch("plugins").find { |p| p["name"] == plugin["name"] }
  raise "Missing plugin in #{dir}" unless entry
  raise "Outdated marketplace in #{dir}" unless entry.fetch("version", plugin["version"]) == plugin["version"]
end

%w[.mcp.json mcp.json].each do |file|
  url = read(file).fetch("mcpServers").fetch("haoman").fetch("url")
  raise "Unexpected MCP endpoint in #{file}" unless url == "https://www.haoman.ai/api/mcp/mcp"
end

skills = Dir.glob("skills/haoman-*").select { |path| File.directory?(path) }
raise "No skills found" if skills.empty?
skills.each do |path|
  header, body = File.read("#{path}/SKILL.md").delete_prefix("---\n").split(/^---\s*$/, 2)
  raise "Missing skill instructions in #{path}" if body.to_s.strip.empty?
  metadata = YAML.safe_load(header)
  raise "Incorrect skill name in #{path}" unless metadata.fetch("name") == File.basename(path)
  raise "Missing description in #{path}" if metadata.fetch("description").strip.empty?
  YAML.safe_load(File.read("#{path}/agents/openai.yaml")).fetch("interface").fetch("display_name")
end
puts "Validated manifests, MCP endpoints and #{skills.size} skills"
