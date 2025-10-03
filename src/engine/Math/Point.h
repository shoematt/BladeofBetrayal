#pragma once

namespace CR
{
	namespace Math
	{
		template<class T>
		class Point
		{
		public:
			Point(void) : m_x(0), m_y(0), m_z(0) {}
			Point(T _x, T _y, T _z) : m_x(_x), m_y(_y), m_z(_z) {}
			~Point(void) {}
			T X() const {return m_x;}
			void X(T _x) {m_x=_x;}
			T Y() const {return m_y;}
			void Y(T _y) {m_y=_y;}
			T Z() const {return m_z;}
			void Z(T _z) {m_z=_z;}
		private:
			T m_x;
			T m_y;
			T m_z;
		};

		typedef Point<float> PointF;
		typedef Point<double> PointD;
		typedef Point<int> PointI;
	}
}
