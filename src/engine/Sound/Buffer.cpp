/*
 *  Buffer.cpp
 *  Bumble Tales
 *
 *  Created by Eric Duhon on 8/29/09.
 *  Copyright 2009 __MyCompanyName__. All rights reserved.
 *
 */

#include "Buffer.h"
#include "Database.h"
//#include <OpenAL/al.h>
//#include <OpenAL/alc.h>
//#include "OpenAL/oalStaticBufferExtension.h"
//#include "OpenAL/oalMacOSX_OALExtensions.h"
#include "OGGHelper.h"
#include "DecompressorFactory.h"
#include <stdint.h>
#include <stdio.h>

using namespace std;
using namespace CR::Sound;
using namespace CR::Database;

Buffer::Buffer(const CR::Database::IRecord* const _record) : m_data(NULL)
{
	std::auto_ptr<IRecordData> data = _record->GetData();
	long compressedSize;
	long compressionType;
	(*data.get()) >> m_dataSize >> compressedSize >> compressionType;

	printf("Buffer: dataSize=%ld, compressedSize=%ld, compressionType=%ld\n",
		   m_dataSize, compressedSize, compressionType);
	fflush(stdout);

	shared_ptr<IDecompressor> decompressor(DecompressorFactory::Instance().Create(compressionType));
	if (!decompressor) {
		printf("ERROR: Failed to create decompressor for type %ld\n", compressionType);
		fflush(stdout);
		throw std::runtime_error("Failed to create decompressor");
	}
	decompressor->Init(*data.get(),compressedSize,m_dataSize);

	m_data = (short*)decompressor->DecompressFull();
	//memset(m_data,0,dataSize);
			
	/*alGenBuffers(1, &m_id);
	
	alBufferDataStaticProcPtr alBufferDataStaticProc = (alBufferDataStaticProcPtr)alcGetProcAddress(NULL, (const ALCchar *)"alBufferDataStatic");	
	alBufferDataStaticProc(m_id,AL_FORMAT_MONO16,m_data,dataSize,16000);*/
}

Buffer::~Buffer()
{	
	//alDeleteBuffers(1, &m_id);
	delete[] m_data;
}
