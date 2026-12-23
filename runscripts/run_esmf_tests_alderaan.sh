#!/bin/bash -l

set -o pipefail

ESMF_TEST_ROOT=/Users/mathomp4/ESMF_Testing
LOGDIR=$ESMF_TEST_ROOT/LogFiles

# Alternate BOPT test cases between even and odd days to fit overnight window:
#   Even days of the month: filter 3 (ESMF_BOPT=O)
#   Odd days of the month:  filter 4 (ESMF_BOPT=g)
DAY_OF_MONTH=$(date +%d)
if (( 10#$DAY_OF_MONTH % 2 == 0 )); then
    FILTER=3
    BOPT_LABEL="O"
else
    FILTER=4
    BOPT_LABEL="g"
fi

mkdir -p "$LOGDIR"

LOGFILE="$LOGDIR/esmf_test_log_$(date +%Y%m%d_%H%M%S).txt"

{
    echo "ESMF nightly tests started: $(date)"
    echo "Host: $(hostname)"
    echo "Running test filter: $FILTER (ESMF_BOPT=$BOPT_LABEL)"
    echo

    module use /Users/mathomp4/modulefiles/Core
    module load GEOSpyD

    cd "$ESMF_TEST_ROOT/esmf-test-scripts" || exit 1

    # Unattended runs cannot reach the SSH agent used for commit signing.
    export GIT_CONFIG_COUNT=1
    export GIT_CONFIG_KEY_0=commit.gpgsign
    export GIT_CONFIG_VALUE_0=false

    git remote update
    git pull -X theirs origin --no-edit

    "$ESMF_TEST_ROOT/esmf-test-scripts/python_scripts/test_esmf.py" \
        -r "$ESMF_TEST_ROOT" \
        -m alderaan \
        --filter "$FILTER" \
        --throttle 1

    status=$?

    echo
    echo "ESMF nightly tests finished: $(date)"
    echo "Exit status: $status"

    exit "$status"
} >"$LOGFILE" 2>&1

