"""ortools_quiet.py -- import after OR-Tools to silence its deprecation warnings.

Some OR-Tools versions warn on every call to a CamelCase method (NewBoolVar, Add, ...) and then call
warnings.simplefilter("default", DeprecationWarning), which re-enables the warning and resets the
once-per-location registry. So the warning prints on every call, and a long CP-SAT build writes
gigabytes of it to stderr. warnings.filterwarnings cannot stop this, since the next call undoes it.
This replaces cp_model's own reference to the warnings module by a no-op, which works whether or not
the installed version has the enable_warnings switch. It touches only cp_model's warnings."""
import types
from ortools.sat.python import cp_model as _cp_model
if hasattr(_cp_model, 'enable_warnings'):
    _cp_model.enable_warnings = False
_cp_model.warnings = types.SimpleNamespace(warn=lambda *a, **k: None, simplefilter=lambda *a, **k: None)
