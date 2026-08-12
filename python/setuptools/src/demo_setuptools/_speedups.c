/* Optional C accelerator for demo_setuptools.
 *
 * Built only when DEMO_BUILD_EXT=1 is set (see setup.py). It exists to exercise the
 * one thing setuptools does that the pure-Python backends do not: compile and ship a
 * platform-specific extension module.
 */
#define PY_SSIZE_T_CLEAN
#include <Python.h>

static PyObject *
greet_c(PyObject *self, PyObject *args)
{
    const char *name = "world";

    if (!PyArg_ParseTuple(args, "|s:greet_c", &name)) {
        return NULL;
    }
    return PyUnicode_FromFormat("Hello, %s!", name);
}

static PyMethodDef speedups_methods[] = {
    {"greet_c", greet_c, METH_VARARGS, "Return a greeting, built in C."},
    {NULL, NULL, 0, NULL}
};

static struct PyModuleDef speedups_module = {
    PyModuleDef_HEAD_INIT,
    "demo_setuptools._speedups",
    "C accelerator for demo_setuptools.",
    -1,
    speedups_methods,
    NULL,
    NULL,
    NULL,
    NULL
};

PyMODINIT_FUNC
PyInit__speedups(void)
{
    return PyModule_Create(&speedups_module);
}
