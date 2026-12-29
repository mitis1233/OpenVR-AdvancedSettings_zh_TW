#pragma once
#include <QString>
#include <cstdio>

namespace crash_handler
{
// Installs process-wide crash hooks. On a crash, when writing to disk is
// enabled, a line naming the exception and faulting module is appended to log,
// and on Windows a minidump (AdvancedSettings-<version>-<time>.dmp) is written
// to directory. On Linux a backtrace is written to the log instead of a dump.
// Call once, after the log file is open (if any). log may be null.
void install( const QString& directory, FILE* log, bool enabled );

// Enables or disables crash reporting/dump writes and updates the log file
// handle (nullptr when no log file is open).
void setEnabled( bool enabled, FILE* log );

// Writes a crash report for the calling thread now. For fatal paths that end
// the process without an exception, such as qFatal(), which Qt ends with
// __fastfail and so bypasses every other hook.
void reportFatal( const char* reason );
} // namespace crash_handler
