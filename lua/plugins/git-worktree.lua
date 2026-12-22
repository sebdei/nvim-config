-- Browse other branches without checkout: each branch gets its own git worktree
-- next to the repo (<repo>-<branch>), which is then searched with fzf-lua.

local function git(args, cwd)
	local out = vim.fn.systemlist(vim.list_extend({ "git", "-C", cwd or vim.uv.cwd() }, args))
	return out, vim.v.shell_error
end

local function repo_root()
	local out, rc = git({ "rev-parse", "--show-toplevel" })
	if rc ~= 0 then
		return nil
	end
	return out[1]
end

-- Path of the worktree that has `branch` checked out, if any
local function find_worktree(root, branch)
	local out = git({ "worktree", "list", "--porcelain" }, root)
	local current
	for _, line in ipairs(out) do
		local wt = line:match("^worktree (.+)$")
		if wt then
			current = wt
		elseif line == "branch refs/heads/" .. branch then
			return current
		end
	end
end

-- Returns the worktree path for the selected fzf-lua git_branches entry,
-- creating the worktree if needed
local function ensure_worktree(entry)
	local marker, branch = entry:match("%s-([%+%*]?)%s+([^ ]+)")
	if not branch then
		vim.notify("Branch nicht erkannt: " .. entry, vim.log.levels.ERROR)
		return nil
	end

	local root = repo_root()
	if not root then
		vim.notify("Kein Git-Repository", vim.log.levels.ERROR)
		return nil
	end
	if marker == "*" then
		return root
	end

	local remote_ref = branch:match("^remotes/(.+)$")
	if not remote_ref then
		local existing = find_worktree(root, branch)
		if existing then
			return existing
		end
	end

	local name = (remote_ref or branch):gsub("[/:]", "-")
	local path = vim.fs.dirname(root) .. "/" .. vim.fs.basename(root) .. "-" .. name
	if vim.uv.fs_stat(path) then
		return path
	end

	-- remote branches are checked out detached, so no local branch gets created
	local args = remote_ref and { "worktree", "add", "--detach", path, remote_ref }
		or { "worktree", "add", path, branch }
	local out, rc = git(args, root)
	if rc ~= 0 then
		vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR)
		return nil
	end
	vim.notify("Worktree angelegt: " .. path)
	return path
end

-- Pick a branch, then run the fzf-lua picker `picker` inside its worktree
local function browse_branch(picker)
	return function()
		local fzf = require("fzf-lua")
		fzf.git_branches({
			prompt = "Branch (" .. picker .. ")> ",
			actions = {
				["enter"] = function(selected)
					local path = selected[1] and ensure_worktree(selected[1])
					if path then
						fzf[picker]({ cwd = path, cwd_prompt = true })
					end
				end,
			},
		})
	end
end

return {
	"ibhagwan/fzf-lua",
	keys = {
		{ "<leader>gwf", browse_branch("files"), desc = "[G]it [W]orktree: [f]iles of branch" },
		{ "<leader>gwg", browse_branch("live_grep"), desc = "[G]it [W]orktree: [g]rep in branch" },
		{
			"<leader>gwl",
			":FzfLua git_worktrees<CR>",
			desc = "[G]it [W]orktree: [l]ist (enter = cd, ctrl-x = remove)",
		},
	},
}
