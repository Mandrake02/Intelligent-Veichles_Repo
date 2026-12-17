/*
 * Academic License - for use in teaching, academic research, and meeting
 * course requirements at degree granting institutions only.  Not for
 * government, commercial, or other organizational use.
 * File: primitives.h
 *
 * MATLAB Coder version            : 26.2
 * C/C++ source code generated on  : 17-Dec-2026 14:57:44
 */

#ifndef PRIMITIVES_H
#define PRIMITIVES_H

/* Include Files */
#include "rtwtypes.h"
#include <stddef.h>
#include <stdlib.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Function Declarations */
extern double a_opt(double t, double v0, double a0, double sf, double vf,
                    double af, double tf);

extern double b_opt(double t, double V, double T, double n0, double b0,
                    double c0, double nf);

extern double c_opt(double t, double V, double T, double n0, double b0,
                    double c0, double nf);

extern void coef_list(double v0, double a0, double sf, double vf, double af,
                      double tf, double coef_list_var[6]);

extern double j_opt(double t, double v0, double a0, double sf, double vf,
                    double af, double tf);

extern void lat_coef_list(double V, double T, double n0, double b0, double c0,
                          double nf, double lat_coef_list_var[6]);

extern double lat_total_cost(double V, double T, double n0, double b0,
                             double c0, double nf);

extern double n_opt(double t, double V, double T, double n0, double b0,
                    double c0, double nf);

extern void primitives_initialize(void);

extern void primitives_terminate(void);

extern double r_opt(double t, double V, double T, double n0, double b0,
                    double c0, double nf);

extern double s_opt(double t, double v0, double a0, double sf, double vf,
                    double af, double tf);

extern void student_collect_primitive(double V, double xTarget, double n0,
                                      double b0, double c0, double nf,
                                      double q[6], double *T, boolean_T *valid);

extern void student_pass_primitive(double v0, double a0, double sf,
                                   double vfmin, double vfmax, double Tmin,
                                   double Tmax, double coeffsT2[6], double *v2,
                                   double *T2, double coeffsT1[6], double *v1,
                                   double *T1);

extern void student_pass_primitive_j0(double v0, double a0, double sf,
                                      double vfmin, double vfmax,
                                      double coefsj0[6], double *vfj0,
                                      double *tfj0);

extern void student_stop_primitive(double v0, double a0, double sf,
                                   double coefs[6], double *maxsf, double *tf);

extern void student_stop_primitive_j0(double v0, double a0, double coefsj0[6],
                                      double *sfj0, double *tfj0);

extern double total_cost(double v0, double a0, double sf, double vf, double af,
                         double tf);

extern double v_opt(double t, double v0, double a0, double sf, double vf,
                    double af, double tf);

#ifdef __cplusplus
}
#endif

#endif
/*
 * File trailer for primitives.h
 *
 * [EOF]
 */
