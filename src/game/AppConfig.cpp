#include "AppConfig.h"
#ifdef __APPLE__
#include <TargetConditionals.h>
#if TARGET_OS_IOS
#include "../platform/ios/s3e_stub.h"
#else
#include "S3e.h"
#endif
#else
#include "S3e.h"
#endif
#include "string.h"

AppConfigSingleton::AppConfigSingleton()
{
	char value[S3E_CONFIG_STRING_MAX];
	s3eConfigGetString("crconfig","platform",value);

	if(strcmp(value,"ipad") == 0)
		m_platformType = IPAD;
	else if(strcmp(value,"iad") == 0)
		m_platformType = IAD;
	else if(strcmp(value,"android") == 0)
		m_platformType = ANDROID;
	else
		m_platformType = PHONE;
}