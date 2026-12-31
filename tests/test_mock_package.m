%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
if exist('nelson.mock.TestCase', 'class') == 0
  addpath([fileparts(mfilename('fullpathext')), '/../functions']);
  i18nHelpers('register', 'mocking', [fileparts(mfilename('fullpathext')), '/..']);
end
%=============================================================================
asserts.istrue(exist('nelson.mock.TestCase', 'class') > 0);
asserts.istrue(exist('nelson.mock.InteractiveTestCase', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.AssignOutputs', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.Invoke', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.DoNothing', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.ThrowException', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.StoreValue', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.ReturnStoredValue', 'class') > 0);
asserts.istrue(exist('nelson.mock.constraints.WasCalled', 'class') > 0);
asserts.istrue(exist('nelson.mock.constraints.WasSet', 'class') > 0);
asserts.istrue(exist('nelson.mock.constraints.WasAccessed', 'class') > 0);
asserts.istrue(exist('nelson.mock.constraints.Occurred', 'class') > 0);
asserts.istrue(exist('nelson.mock.MethodCallBehavior', 'class') > 0);
asserts.istrue(exist('nelson.mock.PropertyBehavior', 'class') > 0);
asserts.istrue(exist('nelson.mock.PropertyGetBehavior', 'class') > 0);
asserts.istrue(exist('nelson.mock.PropertySetBehavior', 'class') > 0);
asserts.istrue(exist('nelson.mock.withAnyInputs', 'file') > 0);
asserts.istrue(exist('nelson.mock.withExactInputs', 'file') > 0);
asserts.istrue(exist('nelson.mock.withNargout', 'file') > 0);
asserts.istrue(exist('nelson.mock.when', 'file') > 0);
asserts.isequal(exist(['scilab.mock.TestCase'], 'class'), 0);
%=============================================================================
tc = nelson.mock.TestCase.forInteractiveUse();
asserts.isequal(class(tc), 'nelson.mock.InteractiveTestCase');
asserts.istrue(isa(tc, 'nelson.mock.TestCase'));
[mock, behavior] = tc.createMock('AddedMethods', {'value', 'nextValue'}, ...
  'AddedProperties', {'Name'}, ...
  'DefaultPropertyValues', struct('Name', 'Unknown'));
asserts.istrue(isa(mock, 'nelson.mock.internal.MockObjectBase'));
asserts.istrue(isa(behavior, 'nelson.mock.internal.BehaviorObjectBase'));
asserts.istrue(ismethod(mock, 'value'));
asserts.istrue(ismethod(behavior, 'value'));
methodBehavior = behavior.value();
propertyBehavior = behavior.Name;
asserts.isequal(class(methodBehavior), 'nelson.mock.MethodCallBehavior');
asserts.isequal(class(propertyBehavior), 'nelson.mock.PropertyBehavior');
asserts.isequal(class(get(propertyBehavior)), 'nelson.mock.PropertyGetBehavior');
asserts.isequal(class(set(propertyBehavior)), 'nelson.mock.PropertySetBehavior');
%=============================================================================
tc.assignOutputsWhen(withExactInputs(behavior.value()), 11);
asserts.isequal(mock.value(), 11);
asserts.checkerror('tc.assignOutputsWhen(behavior.nextValue(), 12)', ...
  i18nHelpers('template', 'mocking:ambiguousMethodCallSpecification'), ...
  'mocking:ambiguousMethodCallSpecification');
%=============================================================================
action = nelson.mock.actions.AssignOutputs(1).repeat(2).then(nelson.mock.actions.AssignOutputs(2));
when(withExactInputs(behavior.nextValue()), action);
asserts.isequal(mock.nextValue(), 1);
asserts.isequal(mock.nextValue(), 1);
asserts.isequal(mock.nextValue(), 2);
%=============================================================================
when(withNargout(1, withExactInputs(behavior.nextValue())), nelson.mock.actions.AssignOutputs(3));
asserts.isequal(mock.nextValue(), 3);
%=============================================================================
withAnyInputs(behavior.nextValue()).when(nelson.mock.actions.AssignOutputs(4));
asserts.isequal(mock.nextValue(10), 4);
%=============================================================================
asserts.isequal(mock.Name, 'Unknown');
mock.Name = 'Ada';
tc.verifySet(set(behavior.Name), nelson.mock.constraints.WasSet('ToValue', 'Ada'));
tc.verifyCalled(withExactInputs(behavior.value()), nelson.mock.constraints.WasCalled());
%=============================================================================
