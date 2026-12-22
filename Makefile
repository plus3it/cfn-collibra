export FIND_CFN = $(GIT_LS_FILES) -- 'Templates/*.tmplt.*' $(FIND_EXCLUDES)

include $(shell test -f .tardigrade-ci || curl -sSL -o .tardigrade-ci "https://raw.githubusercontent.com/plus3it/tardigrade-ci/master/bootstrap/Makefile.bootstrap"; echo .tardigrade-ci)
