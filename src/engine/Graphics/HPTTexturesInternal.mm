#include "HPTTexturesInternal.h"
#include "HPTGraphicsEngineInternal.h"

#ifdef __APPLE__
#include <TargetConditionals.h>
#if TARGET_OS_IOS
#import <Foundation/Foundation.h>
#endif
#endif

extern HPTGraphicsEngineInternal *gengine;

HPTTexturesInternal::HPTTexturesInternal()
{
		entrys = NULL;

}

HPTTexturesInternal::~HPTTexturesInternal()
{
		if(entrys != NULL) delete[] entrys;

}

void HPTTexturesInternal::LoadHGF(char *name)
{
	int color_key_red;
	int color_key_blue;
	int color_key_green;

	// On iOS, resolve file path from bundle
	std::string resolvedPath = name;
#ifdef __APPLE__
#if TARGET_OS_IOS
	NSString *nameNS = [NSString stringWithUTF8String:name];
	NSString *resourcePath = [[NSBundle mainBundle] pathForResource:[nameNS stringByDeletingPathExtension]
														  ofType:[nameNS pathExtension]];
	if (!resourcePath) {
		// Try in bundle root
		NSString *bundlePath = [[NSBundle mainBundle] bundlePath];
		resourcePath = [bundlePath stringByAppendingPathComponent:nameNS];
		if (![[NSFileManager defaultManager] fileExistsAtPath:resourcePath]) {
			resourcePath = nil;
		}
	}
	if (resourcePath) {
		resolvedPath = [resourcePath UTF8String];
		NSLog(@"LoadHGF: Found graphics file at: %@", resourcePath);
	} else {
		NSLog(@"ERROR: LoadHGF: Graphics file not found: %@", nameNS);
	}
#endif
#endif

	printf("LoadHGF: Attempting to open '%s'\n", resolvedPath.c_str());

	FILE* filep;
	if((filep = fopen(resolvedPath.c_str(),"rb")) == NULL)
	{
		printf("ERROR: LoadHGF: Failed to open graphics file: %s\n", resolvedPath.c_str());
		return;
	}
	printf("LoadHGF: Successfully opened graphics file: %s\n", resolvedPath.c_str());
	char temp[3];
	fread(temp,sizeof(char),3,filep);
	if((temp[0] != 'H') || (temp[1] != 'G') || (temp[2] != 'F'))
	{
//		MessageBox(NULL,_T("requested file is not a HGF file"),name,MB_OK);
		fclose(filep);
		return;
	}
	int tempi;
	fread(&tempi,sizeof(int),1,filep);
	if(tempi != 1)
	{
//		MessageBox(NULL,_T("requested file is a HGF file version that is not recognized by this version of the HPT Graphics Engine"),name,MB_OK);
		fclose(filep);
		return;
	}
	if(entrys != NULL) delete[] entrys;

	fread(&num_entrys,sizeof(int),1,filep);

	entrys = new HPTTextureStruct[num_entrys];
		
	for(int count = 0;count < num_entrys;count++)
	{
		fread(&entrys[count].width,sizeof(int),1,filep);
		fread(&entrys[count].height,sizeof(int),1,filep);
		fread(&entrys[count].total_width,sizeof(int),1,filep);
		fread(&entrys[count].total_height,sizeof(int),1,filep);
		//entrys[count].m_halfu = 1.0f/(1.0f*(entrys[count].total_width))*0.375f;
		//entrys[count].m_halfv = 1.0f/(1.0f*entrys[count].total_height)*0.375f;
		fread(&color_key_red,sizeof(int),1,filep);
		fread(&color_key_green,sizeof(int),1,filep);
		fread(&color_key_blue,sizeof(int),1,filep);
		entrys[count].color_key = 0;
		entrys[count].color_key += color_key_red>>3;
		entrys[count].color_key = entrys[count].color_key<<5;
		entrys[count].color_key += color_key_green>>3;
		entrys[count].color_key = entrys[count].color_key<<5;
		entrys[count].color_key += color_key_blue>>3;
		entrys[count].color_key = entrys[count].color_key<<1;

		fread(&entrys[count].default_frame_rate,sizeof(int),1,filep);
		fread(&entrys[count].default_auto_animate,sizeof(bool),1,filep);
		fread(&entrys[count].num_frame_sets,sizeof(int),1,filep);
		entrys[count].frames_per_set = new int[entrys[count].num_frame_sets];
		for(int count2 = 0;count2 < entrys[count].num_frame_sets;count2++)
		{
			fread(&(entrys[count].frames_per_set[count2]),sizeof(int),1,filep);
		}
		fread(&entrys[count].type,sizeof(int),1,filep);
		// Pass the resolved path so textures can be loaded later
		entrys[count].ReadPNG(const_cast<char*>(resolvedPath.c_str()),filep);
		entrys[count].m_halfu = 0.5f/entrys[count].total_width;
		entrys[count].m_halfv = 0.5f/entrys[count].padded_height;
	}



	fclose(filep);
}

int HPTTexturesInternal::GetNumEntrys()
{
	return num_entrys;
}

void HPTTexturesInternal::Free()
{
	for(int count = 0;count < num_entrys;count++)
	{
		entrys[count].FreeTexture();
	}
}

void HPTTexturesInternal::ReLoad()
{
	for(int count = 0;count < num_entrys;count++)
	{
		entrys[count].ReLoad();
	}
}

void HPTTexturesInternal::DumpUsage()
{
	int totalMem = 0;
	for(int count = 0;count < num_entrys;count++)
	{
		int memory = entrys[count].GetNextPowerOf2(entrys[count].total_width)*entrys[count].padded_height*
				entrys[count].numTextures*4;
		if(entrys[count].ref_count != 0)
		{
			printf("%d %d\n",count,memory/1024);
			totalMem += memory;
		}
	}
	printf("total %d\n",totalMem/1024);
}