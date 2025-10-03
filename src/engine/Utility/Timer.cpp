//#include "StdAfx.h"
#include "Timer.h"
#ifdef __APPLE__
#include <TargetConditionals.h>
#if TARGET_OS_IOS
#include "../../platform/ios/s3e_stub.h"
#else
#include <s3e.h>
#endif
#else
#include <s3e.h>
#endif

using namespace CR::Utility;

Timer::Timer(void)
{
	Reset();
}

Timer::~Timer(void)
{
}

/*!
	Reset the total time back to 0. Also resets the last frame time back to 0.
	Generally only used when total time is needed.
*/
void Timer::Reset(void)
{

	starttime = s3eTimerGetMs();
		
	timerFreqInv = 1/1000.0f;
	
	totalTime = 0;
	timeLastFrame = 0;

}

/*!
	Updates the last frame time, and the total time. 
*/
void Timer::Update(void)
{

	currenttime = s3eTimerGetMs();
	timeLastFrame = (currenttime - starttime)*timerFreqInv;
	starttime = currenttime;
	totalTime += timeLastFrame;

}

void Timer::StartFrame()
{
	starttime = s3eTimerGetMs();
}