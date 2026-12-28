#!/bin/bash -ex

DIR=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )
cd ${DIR}

BUILD_DIR=${DIR}/../build/snap/immich

SNAP=/snap/immich/current
mkdir -p ${SNAP}
ln -sfn ${BUILD_DIR} ${SNAP}/immich

export PATH=${SNAP}/immich/path:${PATH}

node --version
perl --version
ffmpeg -version
ffprobe -version

test -f ${SNAP}/immich/build/www/index.html
test -f ${SNAP}/immich/usr/src/app/server/dist/main.js

cd ${SNAP}/immich/usr/src/app/server
node --input-type=module -e "const n = await import('@immich/native-core'); console.log('native-core', n.version(), 'vips', n.vipsVersion())"
for SAMPLE in ${DIR}/../test/samples/sample.jpg ${DIR}/../test/samples/sample.heic; do
    VIPSHOME=${SNAP}/immich/usr/local node --input-type=module -e "const n = await import('@immich/native-core'); const b = await n.decodeImage(process.argv[1], { profile: 'srgb', strict: true }); console.log(process.argv[1], b.width, b.height); b.close()" ${SAMPLE}
done
node --input-type=module -e "const w = await import('@immich/walkrs'); if (typeof w.walk !== 'function') { process.exit(1) } console.log('walkrs ok')"
node -e "require('bcrypt'); console.log('bcrypt ok')"
node -e "require('postgres'); console.log('postgres ok')"

EXIFTOOL=$(find ${SNAP}/immich/usr/src/app/server/node_modules -path '*exiftool-vendored.pl*/bin/exiftool' | head -1)
perl ${EXIFTOOL} -ver
