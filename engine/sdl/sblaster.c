/*
 * OpenBOR - http://www.chronocrash.com
 * -----------------------------------------------------------------------
 * All rights reserved, see LICENSE in OpenBOR root for details.
 *
 * Copyright (c) 2004 - 2014 OpenBOR Team
 */

// A soundblaster interface. No bugs?

#include "sblaster.h"
#include "soundmix.h"
#include "sdlport.h"
#include <stdio.h>
#include <stdlib.h>

static SDL_AudioSpec cspec;
static SDL_AudioDeviceID audio_dev;
static int sample_per_byte;
static int voicevol = 15;
static int buffsize = 4096;

static void callback(void *userdata, Uint8 *stream, int len)
{
	update_sample(stream,len);
	//writeToLogFile("sb call back\n");
}

static int started;

int SB_playstart(int bits, int samplerate)
{
	SDL_AudioSpec spec;
	spec.channels = 2;
	spec.format = bits==16?AUDIO_S16SYS:AUDIO_U8;
	spec.freq = samplerate;
	sample_per_byte = 16/bits*spec.channels;
	spec.samples = buffsize/sample_per_byte/2;
	spec.userdata = NULL;
	spec.callback = callback;

	//SDL_PauseAudio(1);
	SDL_PauseAudioDevice(audio_dev, 1);
	//if (SDL_OpenAudio(&spec,&cspec)<0) return 0;
#ifdef PANDORYDX
	/* Pandory DX: the stock card can be busy for a moment after a launch (SDL's "default" device
	 * fails with "Device or resource busy"). Retry, then fall back to SDL's default device.
	 * The launcher sets AUDIODEV=internal, the stock playback card (see ports/pandory/README.md). */
	{
		int try;
		for (try = 0; try < 4 && !audio_dev; try++)
		{
			if (try == 2) unsetenv("AUDIODEV"); /* never an empty string: ALSA would use a device named "" */
			audio_dev = SDL_OpenAudioDevice(NULL, 0, &spec, &cspec, 0);
			if (!audio_dev)
			{
				fprintf(stderr, "audio: open failed (try %d, AUDIODEV=%s): %s\n", try + 1,
					getenv("AUDIODEV") ? getenv("AUDIODEV") : "(unset)", SDL_GetError());
				SDL_Delay(250);
			}
		}
		if (!audio_dev) return 0;
		fprintf(stderr, "audio: opened, %d Hz, %d channels, %d frames a buffer (%s)\n", cspec.freq,
			cspec.channels, cspec.samples, SDL_GetCurrentAudioDriver());
	}
#else
	if (!(audio_dev = SDL_OpenAudioDevice(NULL, 0, &spec, &cspec, 0))) return 0; //SDL_AUDIO_ALLOW_FREQUENCY_CHANGE | SDL_AUDIO_ALLOW_CHANNELS_CHANGE
#endif
	//SDL_PauseAudio(0);
	SDL_PauseAudioDevice(audio_dev, 0);

	started = 1;
	return 1;
}

void SB_playstop()
{
	//SDL_CloseAudio();
    SDL_CloseAudioDevice(audio_dev);
}

/* The mixer (soundmix.c) reads and writes its channel table from the game thread while the audio
 * callback reads it too: it takes this lock around each change. */
void SB_lock(void)
{
	if (audio_dev) SDL_LockAudioDevice(audio_dev);
}

void SB_unlock(void)
{
	if (audio_dev) SDL_UnlockAudioDevice(audio_dev);
}

void SB_setvolume(char dev, char volume)
{
	if(dev == SB_VOICEVOL)
	{
#ifdef GP2X
		voicevol = volume;
		voicevol = (voicevol * 100) / 15;
		gp2x_sound_set_volume(voicevol, voicevol);
#endif
		voicevol = volume;
	}
}


void SB_updatevolume(int volume)
{
#ifdef GP2X
		int lastvol = 0;
		voicevol += volume;
		if(voicevol > 15) voicevol = 15;
		if(voicevol < 0 ) voicevol = 0;
		lastvol = voicevol;
		voicevol = (voicevol * 100) / 15;
		gp2x_sound_set_volume(voicevol, voicevol);
		voicevol = lastvol;
#endif
}
