#! /bin/bash

cd "$(dirname "$0")"

# quoting here was already "$@"; what was missing is the failure tally the parent wrappers now print, because
# without it a sweep that fails in every child (a branch that does not exist, a message split into pathspecs by a
# parent's unquoted $*) still exits 0. Measured 2026-12-10 on this box: before the parent fix, ./git.sh commit -am
# "merge: ..." reached this level with its message already split, and all 13 repos here failed silently.
failed=0

if ! git "$@"
then
	failed=$((failed + 1))
fi

for dir in *
do
  test "dependencies" = "$dir" && continue
  test -d "$dir" || continue
  echo -- $dir
  cd $dir
  echo -- $dir -- git "$@"
  if ! git "$@"
  then
    failed=$((failed + 1))
  fi
  cd ..
done

if test "$failed" != 0
then
  echo "-- git.sh in $(basename "$(pwd)"): $failed repo(s) failed for: $*"
fi

exit 0
