#include "RecordData.h"
#include "../Utility/BinaryReader.h"
#include "../Utility/ISerializable.h"
#include <stdint.h>

using namespace CR;
using namespace CR::Utility;
using namespace CR::Database;

RecordData::RecordData(BinaryReader *reader)
{
	this->reader = reader;
	reader->Lock();
}

RecordData::~RecordData(void)
{
	reader->UnLock();
}

// Override long operators to read 4 bytes (Windows format) instead of sizeof(long)
IRecordData& RecordData::operator>>(long &data) {
	int32_t temp;
	reader->operator>>(temp);
	data = temp;
	return *this;
}

IRecordData& RecordData::operator>>(unsigned long &data) {
	uint32_t temp;
	reader->operator>>(temp);
	data = temp;
	return *this;
}

/*bool RecordData::CompressingMode() const
{
	return reader->CompressingMode();
}

void RecordData::CompressingMode(bool compressing,unsigned int compresedSize)
{
	reader->CompressingMode(compressing,compresedSize);
}*/

void RecordData::Read(char* data,int size)
{
	reader->Read(data,size);
}
