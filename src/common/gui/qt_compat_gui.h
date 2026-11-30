/**********************************************************************
  qt_compat_gui - GUI-only compatibility shims (Qt::Gui / Qt::Widgets).

  Copyright (C) 2026 Samad Hajinazar

  This source code is released under the New BSD License, (the "License").

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
 ***********************************************************************/

#ifndef COMMON_QT_COMPAT_GUI_H
#define COMMON_QT_COMPAT_GUI_H

#include <QtGlobal>
#include <QCoreApplication>
#include <QMouseEvent>
#include <QPoint>

// GUI Qt compatibility helpers.
namespace QtCompat {

// Settings made before the GUI application is created.
inline void setGuiApplicationAttributes()
{
  // Scale the GUI on high-DPI screens: Qt6 does this by default but
  //   Qt5 (5.6 and later) needs it set here.
#if QT_VERSION >= QT_VERSION_CHECK(5, 6, 0) && QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
  QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
  QCoreApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
#endif

  // Draw all dialogs with Qt itself, not as native platform dialogs.
  //   (The setting exists from Qt 5.7; earlier versions have no native
  //   message boxes.)
#if QT_VERSION >= QT_VERSION_CHECK(5, 7, 0)
  QCoreApplication::setAttribute(Qt::AA_DontUseNativeDialogs);
#endif
}

// Return the local mouse position.
inline QPoint mouseEventPos(const QMouseEvent& event)
{
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
  return event.position().toPoint();
#else
  return event.localPos().toPoint();
#endif
}

} // namespace QtCompat

#endif // COMMON_QT_COMPAT_GUI_H
