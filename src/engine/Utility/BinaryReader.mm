//#include "StdAfx.h"
#include "BinaryReader.h"
#include "StringUtil.h"
#include "Guid.h"
#include "string.h"
#include <stdint.h>

#ifdef __APPLE__
#include <TargetConditionals.h>
#if TARGET_OS_IOS
#import <Foundation/Foundation.h>
#endif
#endif

using namespace std;
using namespace CR::Utility;

BinaryReader::BinaryReader(const wstring &fileName)/* :
                          compressing(false),
                          compressStream(NULL),compressBuffer(NULL)*/
{
	string filePath = Convert()(fileName);

#ifdef __APPLE__
#if TARGET_OS_IOS
	// On iOS, files are in the app bundle
	NSString *fileNameNS = [NSString stringWithUTF8String:filePath.c_str()];

	// First try to find as a resource
	NSString *resourcePath = [[NSBundle mainBundle] pathForResource:[fileNameNS stringByDeletingPathExtension]
															  ofType:[fileNameNS pathExtension]];

	// If not found as resource, try in the bundle root
	if (!resourcePath) {
		NSString *bundlePath = [[NSBundle mainBundle] bundlePath];
		resourcePath = [bundlePath stringByAppendingPathComponent:fileNameNS];

		// Check if file exists at bundle root
		if (![[NSFileManager defaultManager] fileExistsAtPath:resourcePath]) {
			resourcePath = nil;
		}
	}

	if (resourcePath) {
		filePath = [resourcePath UTF8String];
		NSLog(@"Found resource at: %@", resourcePath);
	} else {
		NSLog(@"ERROR: Could not find resource: %@", fileNameNS);
		NSLog(@"Bundle path: %@", [[NSBundle mainBundle] bundlePath]);

		// List files in bundle to help debug
		NSArray *files = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:[[NSBundle mainBundle] bundlePath] error:nil];
		NSLog(@"Files in bundle: %@", files);
	}
#endif
#endif

	m_file = fopen(filePath.c_str(),"rb");
	if (!m_file) {
		NSLog(@"ERROR: Failed to open file: %s (errno: %d)", filePath.c_str(), errno);
	}
	//stream.open(Convert()(fileName).c_str(),std::ios::in | std::ios::binary);
}

BinaryReader::~BinaryReader(void)
{
	/*if(compressBuffer != NULL)
		delete[] compressBuffer;*/
	//stream.close();
	if(m_file)
		fclose(m_file);
}

/*void BinaryReader::CompressingMode(bool compressing,unsigned int compresedSize)
{
	if(!this->compressing && compressing)
	{

		if(compressStream != NULL)
			delete compressStream;
		compressStream = new z_stream();
		memset(compressStream, 0, sizeof(z_streamp));
		compressStream->data_type = Z_BINARY;
		if(compressBuffer != NULL)
			delete[] compressBuffer;
		compressBuffer = new char[compresedSize];
		memset(compressBuffer, 0, compresedSize);
		compressStream->avail_in = compresedSize;
		compressStream->next_in = reinterpret_cast<Bytef*>(compressBuffer);
		stream.rdbuf()->sgetn(compressBuffer,compresedSize);
		inflateInit(compressStream);	
	}
	else if(this->compressing && !compressing)
	{
		inflateEnd(compressStream);
		if(compressStream != NULL)
		{
			delete compressStream;
			compressStream = NULL;
		}
		if(compressBuffer != NULL)
		{
			delete[] compressBuffer;
			compressBuffer = NULL;
		}
	}
	this->compressing = compressing;
}*/

/*!
	Writes the data out unaltered. Any information needed to recover the data(i.e. its length)
	must be written out manually.
*/
void BinaryReader::Read(char* data,int size)
{
	/*if(compressing)
	{
		compressStream->avail_out = size;
		compressStream->next_out = reinterpret_cast<Bytef*>(data);
		while(compressStream->avail_out > 0)
		{
			inflate(compressStream,Z_SYNC_FLUSH);
		}
	}
	else*/
		//stream.rdbuf()->sgetn(data,size);
	if (m_file) {
		fread(data,sizeof(char),size,m_file);
	} else {
		NSLog(@"ERROR: Attempting to read from NULL file pointer");
	}
}

/*!
	Writes a length prefixed string out the binary file. The length is written first
	to make reading the string back easier. the length is written out in variable length format.
	The least signifigant "byts" is written first. only the lower 7 bits of each byte are actually
	part of the length though. The most signifigant bit signals wether or not there is another byte
	that needs to be read for the length. This makes it effecient at storing short strings as well as
	long strings. BinaryWriter only supports unicode strings. Null terminating characters are not saved out.
*/
BinaryReader& BinaryReader::operator>>(wstring &data)
{
	unsigned long length = 0;
	unsigned char lengthSegment;
	bool more = true;
	unsigned long shiftAmount = 0;
	while(more)
	{
		(*this) >> lengthSegment;
		more = (lengthSegment & 0x80) != 0;
		length |= static_cast<unsigned long>(lengthSegment) << shiftAmount;
		shiftAmount += 7;
	}
	data.clear();

	// The file format uses 2-byte wchar_t (Windows format)
	// On platforms where wchar_t is 4 bytes (iOS/macOS), we need to convert
	if (sizeof(wchar_t) == 4) {
		// Read as 2-byte characters and convert to 4-byte wchar_t
		uint16_t *tempString16 = new uint16_t[length+1];
		Read(reinterpret_cast<char*>(tempString16), length * 2);
		tempString16[length] = 0;

		// Convert to native wchar_t
		wchar_t *tempString = new wchar_t[length+1];
		for (unsigned long i = 0; i <= length; i++) {
			tempString[i] = static_cast<wchar_t>(tempString16[i]);
		}
		delete[] tempString16;

		data += tempString;
		delete[] tempString;
	} else {
		// Native 2-byte wchar_t, can read directly
		wchar_t *tempString = new wchar_t[length+1];
		Read(reinterpret_cast<char*>(tempString), length * 2);
		tempString[length] = 0;

		data += tempString;
		delete[] tempString;
	}

	return *this;
}

// Specialized operator for Guid to handle cross-platform size differences
// GUIDs are always 16 bytes (4 x uint32_t) in the file format
BinaryReader& BinaryReader::operator>>(CR::Utility::Guid &data)
{
	uint32_t data1, data2, data3, data4;
	(*this) >> data1;
	(*this) >> data2;
	(*this) >> data3;
	(*this) >> data4;
	data = CR::Utility::Guid(data1, data2, data3, data4);
	return *this;
}
