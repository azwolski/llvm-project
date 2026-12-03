// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DFN_ATTR %s 2>&1 | FileCheck --check-prefix=FN-ATTR %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DPARAM_ATTR %s 2>&1 | FileCheck --check-prefix=PARAM-ATTR %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DRET_ATTR %s 2>&1 | FileCheck --check-prefix=RET-ATTR %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DNEG_ARG_ATTR %s 2>&1 | FileCheck --check-prefix=NEG-ARG-ATTR %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DNEG_RET_ATTR %s 2>&1 | FileCheck --check-prefix=NEG-RET-ATTR %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DRET_IMMARG_DEFAULT %s 2>&1 | FileCheck --check-prefix=RET-IMMARG-DEFAULT %s
// RUN: not llvm-tblgen -gen-intrinsic-impl -I %p/../../include -DNEG_ARGINFO %s 2>&1 | FileCheck --check-prefix=NEG-ARGINFO %s

#define TEST_INTRINSICS_SUPPRESS_DEFS
include "llvm/IR/Intrinsics.td"

#ifdef FN_ATTR
// FN-ATTR: error: NoAlias is not a function attribute
def IntrBadFnAttr : IntrinsicFnAttr<NoAlias>;
def int_bad_fn_attr : Intrinsic<[], [], [IntrBadFnAttr]>;
#endif

#ifdef PARAM_ATTR
// PARAM-ATTR: error: Cold is not a ParamAttr
def int_bad_param_attr : Intrinsic<[], [llvm_i32_ty],
                                   [IntrinsicArgAttr<ArgIndex<0>, Cold>]>;
#endif

#ifdef RET_ATTR
// RET-ATTR: error: ReadOnly is not a RetAttr
def int_bad_ret_attr : Intrinsic<[llvm_ptr_ty], [],
                                 [IntrinsicArgAttr<RetIndex, ReadOnly>]>;
#endif

#ifdef NEG_ARG_ATTR
// NEG-ARG-ATTR: error: IntrinsicArgAttr requires non-negative ArgNo
def int_neg_arg_attr : Intrinsic<[llvm_i32_ty], [llvm_i32_ty],
                                 [ImmArg<ArgIndex<-2>>]>;
#endif

#ifdef NEG_RET_ATTR
// NEG-RET-ATTR: error: IntrinsicArgAttr requires non-negative ArgNo
def int_neg_ret_attr : Intrinsic<[llvm_i32_ty], [llvm_i32_ty],
                                 [NoUndef<AttrIndex<-1>>]>;
#endif

#ifdef RET_IMMARG_DEFAULT
// RET-IMMARG-DEFAULT: error: ImmArg default requires ArgNo >= 1 (0 is return value)
class RetImmArg<DefaultValue val> : ImmArg<ArgIndex<0>, val> {
  let ArgNo = 0;
  let Attr = NoUndef;
}
def int_ret_immarg_default : Intrinsic<[llvm_i32_ty], [llvm_i32_ty],
                                       [RetImmArg<DefaultValue<1>>]>;
#endif

#ifdef NEG_ARGINFO
// NEG-ARGINFO: error: ArgInfo requires ArgNo >= 1 (0 is return value)
def int_neg_arginfo : Intrinsic<[llvm_i32_ty], [llvm_i32_ty],
                                [ArgInfo<ArgIndex<-2>, [ArgName<"x">]>]>;
#endif
