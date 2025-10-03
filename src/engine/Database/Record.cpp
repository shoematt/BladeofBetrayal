#include "Record.h"
#include "RecordData.h"
#include "../Utility/FunctionObjects.h"
#include "DatabaseImpl.h"
#include <stdio.h>
#include <stdint.h>

using namespace std;
//using namespace tr1;
using namespace CR;
using namespace CR::Utility;
using namespace CR::Database;

Record::Record(Guid &id, long long length, BinaryReader &reader,
			   DatabaseImpl *_database) : reader(reader), database(_database)
{
	this->id = id;
	this->length = length;

	// The file was written on Windows where long=4 bytes, long long=8 bytes
	// On iOS/macOS, long=8 bytes, so we need to read as int32_t
	int32_t childrenSize32;
	reader >> childrenSize32;
	long childrenSize = childrenSize32;

	long long childrenStartPosition;
	reader >> childrenStartPosition;

	printf("Record: childrenSize=%ld (read as %d), childrenStartPosition=%lld, currentPos=%ld\n",
		   childrenSize, childrenSize32, childrenStartPosition, reader.Position());
	fflush(stdout);

	// Sanity check for childrenSize
	if (childrenSize < 0 || childrenSize > 1000000) {
		printf("ERROR: Invalid childrenSize: %ld - likely data corruption\n", childrenSize);
		fflush(stdout);
		throw std::length_error("Invalid childrenSize in Record constructor");
	}

	dataPosition = reader.Position();

	reader.Position(childrenStartPosition);
	vchildren.reserve(childrenSize);
	for(int i =0;i < childrenSize;i++)
	{
		long long startPosition = reader.Position();
		Guid childId;
		reader >> childId;
		long long childLength;
		reader >> childLength;

		printf("Record child %d: childLength=%lld\n", i, childLength);
		fflush(stdout);

		IRecord *childRecord = new Record(childId,childLength,reader,_database);
		vchildren.push_back(childRecord);
		reader.Position(startPosition+childLength);
		database->AddRecord(childRecord);
	}
}

Record::~Record(void)
{

}

const IRecord* const Record::GetRecord(const Guid& key) const
{
	return database->GetRecord(key);	
}

auto_ptr<IRecordData> Record::GetData() const
{
	reader.Position(dataPosition);
	//reader.CompressingMode(false,0);
	return auto_ptr<IRecordData>(new RecordData(&reader));
}