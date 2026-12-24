.PHONY: help clean deps build package push
.DEFAULT_GOAL := help

help:
	@echo "make deps | build | clean | package | push  [QPM_FLAGS=--offline]"

deps:
	qpm2 restore $(QPM_FLAGS)

build: deps
	cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release $(ARGS)
	cmake --build build --parallel 6

clean:
	cmake --build build --target clean

package: build
	qpm2 qmod zip --skip_build --offline BeatTogether.qmod

push: build
	adb push build/libBeatTogether.so /sdcard/ModData/com.beatgames.beatsaber/Modloader/mods/libBeatTogether.so
	adb shell am force-stop com.beatgames.beatsaber
