#include "GameEngine.h"

namespace utils
{
	static Bitmap* ResizeBitmap(Bitmap* bmp, int scaleX, int scaleY)
	{
		HWND hWindow = GAME_ENGINE->GetWindow();
		HDC hDC = GetDC(hWindow);
		HBITMAP hBmp = bmp->GetHandle();

		BITMAP original;
		GetObject(hBmp, sizeof(BITMAP), &original);
		int originalW = original.bmWidth;
		int originalH = original.bmHeight;
		int bitsPixel = original.bmBitsPixel;

		int scaledW = (originalW * scaleX);
		int scaledH = (originalH * scaleY);



		BITMAPINFO bmi{};
		bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
		bmi.bmiHeader.biWidth = scaledW;
		bmi.bmiHeader.biHeight = -scaledH;
		bmi.bmiHeader.biPlanes = 1;
		bmi.bmiHeader.biBitCount = (WORD)(bitsPixel);
		bmi.bmiHeader.biCompression = BI_RGB;


		// get original
		BYTE* originalPixels = new BYTE[originalW * originalH * (bitsPixel / 8)]; // 8 bits per byte 

		GetDIBits(hDC, hBmp, 0, originalH, originalPixels, &bmi, DIB_RGB_COLORS); // original pixels are now stored in array and can be resized!

		// resize
		BYTE* resizedPixels = new BYTE[scaledW * scaledH * (bitsPixel / 8)]; // every byte is 8 bits, so divide by 8
		for (int y{}; y < scaledH; ++y)
		{
			for (int x{}; x < scaledW; ++x)
			{

				int originalX = (int)(x / scaleX);
				int originalY = (int)(y / scaleY);
				int originalIndex = (originalY * originalW + originalX) * (bitsPixel/8); // we index a 1D array of pixels making sure we adress each pixel individually

				int scaledIndex = (y * scaledW + x) * (bitsPixel/8);
				
				// copy the pixel data to scaled version
				for (int byte{}; byte < (bitsPixel / 8); ++byte)
				{
					resizedPixels[scaledIndex + byte] = originalPixels[originalIndex + byte];
				}

			}
		}

		HBITMAP scaledBitmap = CreateCompatibleBitmap(hDC, scaledW, scaledH);
		SetDIBits(hDC, scaledBitmap, 0, scaledH, resizedPixels, &bmi, DIB_RGB_COLORS);
		
		delete[] originalPixels;
		delete[] resizedPixels;
		ReleaseDC(nullptr, hDC);

		return new Bitmap(scaledBitmap);

	}
};