# keeps ~/nucleofuge and github in step without ever committing anything itself, so commits stay
# whatever the agents and i made them. pulls what the goals page wrote to todo.org and pushes the
# local commits, but only while the work tree is clean and nothing is halfway through
set repo $argv[1]
cd $repo; or exit 1

test (git branch --show-current) = main; or begin
    echo "not on main, leaving it alone"
    exit 0
end
set git_dir (git rev-parse --git-dir)
for busy in rebase-merge rebase-apply MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD index.lock
    test -e $git_dir/$busy; and begin
        echo "git is busy ($busy), trying again later"
        exit 0
    end
end
# untracked files are left out, a stray one would otherwise hold the sync up forever
test -z "$(git status --porcelain --untracked-files=no)"; or begin
    echo "uncommitted changes, trying again later"
    exit 0
end

git fetch -q origin main; or exit 1
set behind (git rev-list --count HEAD..origin/main)
if test $behind -gt 0
    git rebase -q origin/main; or begin
        git rebase --abort
        echo "rebasing onto origin/main conflicted, sort it out by hand" >&2
        exit 1
    end
end
set ahead (git rev-list --count origin/main..HEAD)
test $ahead -gt 0; and begin
    git push -q origin main; or exit 1
end
echo "pulled $behind, pushed $ahead"
