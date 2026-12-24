.PHONY: package check
package:
	mkdir -p dist
	zip -q -X -FS dist/SpaceX-TV-Roku.zip manifest banner.png source/*.brs components/*.xml components/*.brs
	unzip -tq dist/SpaceX-TV-Roku.zip

check:
	bsc --create-package false --copy-to-staging false
	brs -r tests source/feed.brs tests/feed.test.brs | grep -Fx 'Feed tests passed'
