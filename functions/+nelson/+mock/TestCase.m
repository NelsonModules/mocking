%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef TestCase < handle
  properties (Access = protected)
    MockObjectBaseClass = 'nelson.mock.internal.MockObjectBase'
    BehaviorObjectBaseClass = 'nelson.mock.internal.BehaviorObjectBase'
  end

  methods (Static)
    function obj = forInteractiveUse()
      obj = nelson.mock.InteractiveTestCase();
    end
  end

  methods
    function [mock, behavior] = createMock(self, varargin)
      options = self.parseCreateMock(varargin{:});
      state = nelson.mock.internal.State(options.methods, options.properties, options.events, ...
        options.strict, options.defaults);
      generatedClasses = self.generateClasses(options);
      if isempty(options.superclass)
        mock = feval(generatedClasses.mock, state);
      else
        try
          mock = feval(generatedClasses.mock, state, options.constructorInputs);
        catch ex
          error('mocking:unsupportedSuperclass', 'Mock class could not be created for the requested superclass. %s', ex.message);
        end
      end
      behavior = feval(generatedClasses.behavior, state);
    end

    function assignOutputsWhen(self, behavior, varargin)
      values = varargin;
      nelson.mock.internal.applyWhen(behavior, nelson.mock.actions.AssignOutputs(values{:}));
    end

    function throwExceptionWhen(self, behavior, varargin)
      action = nelson.mock.actions.ThrowException(varargin{:});
      nelson.mock.internal.applyWhen(behavior, action);
    end

    function storeValueWhen(self, behavior)
      action = nelson.mock.actions.StoreValue();
      nelson.mock.internal.applyWhen(behavior, action);
    end

    function returnStoredValueWhen(self, behavior)
      action = nelson.mock.actions.ReturnStoredValue();
      nelson.mock.internal.applyWhen(behavior, action);
    end

    function history = getMockHistory(self, mock)
      state = self.stateFromMock(mock);
      history = state.historyArray();
    end

    function clearMockHistory(self, mock)
      state = self.stateFromMock(mock);
      state.clearHistory();
    end

    function verifyCalled(self, behavior, varargin)
      self.qualify(true, behavior, varargin, 'called');
    end

    function assertCalled(self, varargin)
      self.verifyCalled(varargin{:});
    end

    function assumeCalled(self, varargin)
      self.verifyCalled(varargin{:});
    end

    function fatalAssertCalled(self, varargin)
      self.verifyCalled(varargin{:});
    end

    function verifyNotCalled(self, behavior, varargin)
      self.qualify(false, behavior, varargin, 'called');
    end

    function assertNotCalled(self, varargin)
      self.verifyNotCalled(varargin{:});
    end

    function assumeNotCalled(self, varargin)
      self.verifyNotCalled(varargin{:});
    end

    function fatalAssertNotCalled(self, varargin)
      self.verifyNotCalled(varargin{:});
    end

    function verifySet(self, behavior, varargin)
      self.qualify(true, behavior, varargin, 'set');
    end

    function assertSet(self, varargin)
      self.verifySet(varargin{:});
    end

    function assumeSet(self, varargin)
      self.verifySet(varargin{:});
    end

    function fatalAssertSet(self, varargin)
      self.verifySet(varargin{:});
    end

    function verifyNotSet(self, behavior, varargin)
      self.qualify(false, behavior, varargin, 'set');
    end

    function assertNotSet(self, varargin)
      self.verifyNotSet(varargin{:});
    end

    function assumeNotSet(self, varargin)
      self.verifyNotSet(varargin{:});
    end

    function fatalAssertNotSet(self, varargin)
      self.verifyNotSet(varargin{:});
    end

    function verifyAccessed(self, behavior, varargin)
      self.qualify(true, behavior, varargin, 'accessed');
    end

    function assertAccessed(self, varargin)
      self.verifyAccessed(varargin{:});
    end

    function assumeAccessed(self, varargin)
      self.verifyAccessed(varargin{:});
    end

    function fatalAssertAccessed(self, varargin)
      self.verifyAccessed(varargin{:});
    end

    function verifyNotAccessed(self, behavior, varargin)
      self.qualify(false, behavior, varargin, 'accessed');
    end

    function assertNotAccessed(self, varargin)
      self.verifyNotAccessed(varargin{:});
    end

    function assumeNotAccessed(self, varargin)
      self.verifyNotAccessed(varargin{:});
    end

    function fatalAssertNotAccessed(self, varargin)
      self.verifyNotAccessed(varargin{:});
    end
  end

  methods (Access = protected)
    function options = parseCreateMock(obj, varargin)
      options = obj.defaultOptions();
      if ~isempty(varargin) && ~obj.isOptionName(varargin{1})
        options.superclass = obj.textScalar(varargin{1}, 'superclass');
        varargin(1) = [];
      end
      if mod(numel(varargin), 2) ~= 0
        error('mocking:invalidArguments', 'Name-value arguments must be paired.');
      end
      k = 1;
      while k <= numel(varargin)
        name = obj.textScalar(varargin{k}, 'option name');
        value = varargin{k + 1};
        options = obj.applyOption(options, name, value);
        k = k + 2;
      end
      options.methods = obj.uniqueNames([options.addedMethods, options.mockedMethods]);
      options.properties = obj.uniqueNames(options.addedProperties);
      options.events = obj.uniqueNames(options.addedEvents);
    end

    function options = defaultOptions(self)
      options = struct();
      options.superclass = '';
      options.addedMethods = {};
      options.mockedMethods = {};
      options.addedProperties = {};
      options.addedEvents = {};
      options.defaults = struct();
      options.strict = false;
      options.constructorInputs = {};
      options.methods = {};
      options.properties = {};
      options.events = {};
    end

    function options = applyOption(obj, options, name, value)
      switch lower(name)
        case 'addedmethods'
          options.addedMethods = obj.names(value, name);
        case 'mockedmethods'
          options.mockedMethods = obj.names(value, name);
        case 'addedproperties'
          options.addedProperties = obj.names(value, name);
        case 'addedevents'
          options.addedEvents = obj.names(value, name);
        case 'defaultpropertyvalues'
          options.defaults = obj.defaultValues(value);
        case 'strict'
          options.strict = obj.logicalScalar(value, name);
        case 'constructorinputs'
          if ~iscell(value)
            error('mocking:invalidConstructorInputs', 'ConstructorInputs must be a cell array.');
          end
          options.constructorInputs = value;
        otherwise
          error('mocking:unknownOption', 'Unknown mock option.');
      end
    end

    function tf = isOptionName(obj, value)
      if ~(ischar(value) || (isstring(value) && isscalar(value)))
        tf = false;
        return
      end
      names = {'AddedMethods', 'AddedProperties', 'AddedEvents', 'DefaultPropertyValues', ...
        'MockedMethods', 'Strict', 'ConstructorInputs'};
      tf = any(strcmpi(char(value), names));
    end

    function values = names(obj, value, optionName)
      if isempty(value)
        values = {};
      elseif isstring(value)
        values = cellstr(value(:));
      elseif iscellstr(value)
        values = value(:)';
      else
        error('mocking:invalidNameList', '%s must be a string array or cellstr array.', optionName);
      end
      for k = 1:numel(values)
        if ~isvarname(values{k})
          error('mocking:invalidName', 'Mock member names must be valid identifiers.');
        end
      end
    end

    function values = uniqueNames(self, items)
      values = {};
      for k = 1:numel(items)
        if ~any(strcmp(values, items{k}))
          values{end + 1} = items{k};
        end
      end
    end

    function defaults = defaultValues(obj, value)
      if isempty(value)
        defaults = struct();
        return
      end
      if ~isstruct(value) || ~isscalar(value)
        error('mocking:invalidDefaultPropertyValues', 'DefaultPropertyValues must be a scalar structure.');
      end
      names = fieldnames(value);
      for k = 1:numel(names)
        if ~isvarname(names{k})
          error('mocking:invalidDefaultPropertyName', 'Default property names must be valid identifiers.');
        end
      end
      defaults = value;
    end

    function value = textScalar(self, input, label)
      if ~(ischar(input) || (isstring(input) && isscalar(input)))
        error('Nelson:validators:mustBeTextScalar', '%s must be a character vector or string scalar.', label);
      end
      value = char(input);
    end

    function value = logicalScalar(self, input, label)
      if ~(islogical(input) && isscalar(input))
        error('Nelson:validators:mustBeLogicalScalar', '%s must be a logical scalar.', label);
      end
      value = input;
    end

    function generatedClasses = generateClasses(obj, options)
      folder = [tempdir(), 'nelson_mock'];
      if ~isfolder(folder)
        mkdir(folder);
      end
      id = obj.classIdentifier();
      mockClass = ['NelsonMock_', id];
      behaviorClass = ['NelsonMockBehavior_', id];
      obj.writeLines([folder, '/', mockClass, '.m'], obj.mockClassLines(mockClass, options));
      obj.writeLines([folder, '/', behaviorClass, '.m'], obj.behaviorClassLines(behaviorClass, options));
      addpath(folder);
      rehash();
      generatedClasses = struct();
      generatedClasses.mock = mockClass;
      generatedClasses.behavior = behaviorClass;
    end

    function id = classIdentifier(self)
      id = createGUID();
      id = strrep(id, '-', '_');
      id = strrep(id, '{', '');
      id = strrep(id, '}', '');
    end

    function lines = mockClassLines(obj, className, options)
      baseClass = obj.MockObjectBaseClass;
      if isempty(options.superclass)
        header = ['classdef ', className, ' < ', baseClass];
      else
        header = ['classdef ', className, ' < ', options.superclass, ' & ', baseClass];
      end
      lines = {header; '  properties (Dependent)'};
      lines = obj.appendNames(lines, options.properties, '    ');
      lines{end + 1} = '  end';
      lines{end + 1} = '  events';
      lines = obj.appendNames(lines, options.events, '    ');
      lines{end + 1} = '  end';
      lines{end + 1} = '  methods';
      if isempty(options.superclass)
        lines{end + 1} = ['    function obj = ', className, '(state)'];
      else
        lines{end + 1} = ['    function obj = ', className, '(state, constructorInputs)'];
        lines{end + 1} = ['      obj@', options.superclass, '(constructorInputs{:});'];
      end
      lines{end + 1} = ['      obj@', baseClass, '();'];
      lines{end + 1} = '      obj.MockState = state;';
      lines{end + 1} = '    end';
      lines = obj.appendMockMethods(lines, options.methods);
      lines = obj.appendMockProperties(lines, options.properties);
      lines{end + 1} = '  end';
      lines{end + 1} = 'end';
    end

    function lines = behaviorClassLines(obj, className, options)
      baseClass = obj.BehaviorObjectBaseClass;
      lines = {['classdef ', className, ' < ', baseClass]; ...
        '  properties (Dependent)'};
      lines = obj.appendNames(lines, options.properties, '    ');
      lines{end + 1} = '  end';
      lines{end + 1} = '  events';
      lines = obj.appendNames(lines, options.events, '    ');
      lines{end + 1} = '  end';
      lines{end + 1} = '  methods';
      lines{end + 1} = ['    function obj = ', className, '(state)'];
      lines{end + 1} = ['      obj@', baseClass, '();'];
      lines{end + 1} = '      obj.MockState = state;';
      lines{end + 1} = '    end';
      lines = obj.appendBehaviorMethods(lines, options.methods);
      lines = obj.appendBehaviorProperties(lines, options.properties);
      lines{end + 1} = '  end';
      lines{end + 1} = 'end';
    end

    function lines = appendNames(self, lines, names, prefix)
      for k = 1:numel(names)
        lines{end + 1} = [prefix, names{k}];
      end
    end

    function lines = appendMockMethods(obj, lines, names)
      for k = 1:numel(names)
        name = names{k};
        lines{end + 1} = ['    function varargout = ', name, '(obj, varargin)'];
        lines{end + 1} = '      if nargout == 0';
        lines{end + 1} = ['        obj.mockInvoke(''', name, ''', varargin, 0);'];
        lines{end + 1} = '      else';
        lines{end + 1} = ['        obj.MockState.validateInvokeOutputs(''', name, ''', varargin, nargout);'];
        lines{end + 1} = ['        [varargout{1:nargout}] = obj.mockInvoke(''', name, ''', varargin, nargout);'];
        lines{end + 1} = '      end';
        lines{end + 1} = '    end';
      end
    end

    function lines = appendMockProperties(obj, lines, names)
      for k = 1:numel(names)
        name = names{k};
        lines{end + 1} = ['    function value = get.', name, '(obj)'];
        lines{end + 1} = ['      value = obj.mockGet(''', name, ''');'];
        lines{end + 1} = '    end';
        lines{end + 1} = ['    function set.', name, '(obj, value)'];
        lines{end + 1} = ['      obj.mockSet(''', name, ''', value);'];
        lines{end + 1} = '    end';
      end
    end

    function lines = appendBehaviorMethods(obj, lines, names)
      for k = 1:numel(names)
        name = names{k};
        lines{end + 1} = ['    function behavior = ', name, '(obj, varargin)'];
        lines{end + 1} = ['      behavior = obj.mockMethodBehavior(''', name, ''', varargin);'];
        lines{end + 1} = '    end';
      end
    end

    function lines = appendBehaviorProperties(obj, lines, names)
      for k = 1:numel(names)
        name = names{k};
        lines{end + 1} = ['    function behavior = get.', name, '(obj)'];
        lines{end + 1} = ['      behavior = obj.mockPropertyBehavior(''', name, ''');'];
        lines{end + 1} = '    end';
      end
    end

    function writeLines(self, filename, lines)
      fid = fopen(filename, 'wt');
      if fid < 0
        error('mocking:cannotWriteClass', 'Cannot write generated mock class.');
      end
      for k = 1:numel(lines)
        fprintf(fid, '%s\n', lines{k});
      end
      fclose(fid);
    end

    function state = stateFromMock(self, mock)
      if ~ismethod(mock, 'mockState')
        error('mocking:invalidMock', 'Input must be a mock object.');
      end
      state = mock.mockState();
    end

    function qualify(obj, expected, behavior, extras, label)
      constraint = obj.defaultConstraint(label);
      if ~isempty(extras)
        constraint = extras{1};
      end
      if isa(constraint, 'nelson.mock.constraints.Occurred')
        if iscell(behavior)
          state = behavior{1}.State;
          obj.validateBehaviorArray(behavior);
        else
          state = behavior(1).State;
          obj.validateBehaviorArray(behavior);
        end
        passed = state.sequenceOccurred(behavior, constraint.RespectingOrder);
        count = numel(behavior);
      else
        obj.validateBehavior(behavior);
        count = behavior.State.countMatches(behavior, constraint);
        passed = constraint.countAccepts(count);
      end
      if ~expected
        passed = ~passed;
      end
      if ~passed
        error('mocking:qualificationFailed', obj.qualificationMessage(expected, behavior, count, label));
      end
    end

    function constraint = defaultConstraint(self, label)
      switch label
        case 'set'
          constraint = nelson.mock.constraints.WasSet();
        case 'accessed'
          constraint = nelson.mock.constraints.WasAccessed();
        otherwise
          constraint = nelson.mock.constraints.WasCalled();
      end
    end

    function msg = qualificationMessage(self, expected, behavior, count, label)
      if expected
        switch label
          case 'called'
            template = _('Expected %s to be called. Observed count: %d.');
          case 'set'
            template = _('Expected %s to be set. Observed count: %d.');
          otherwise
            template = _('Expected %s to be accessed. Observed count: %d.');
        end
      else
        switch label
          case 'called'
            template = _('Expected %s not to be called. Observed count: %d.');
          case 'set'
            template = _('Expected %s not to be set. Observed count: %d.');
          otherwise
            template = _('Expected %s not to be accessed. Observed count: %d.');
        end
      end
      msg = sprintf(template, behavior.Name, count);
    end

    function validateBehaviorArray(obj, behaviors)
      for k = 1:numel(behaviors)
        if iscell(behaviors)
          behavior = behaviors{k};
        else
          behavior = behaviors(k);
        end
        obj.validateBehavior(behavior);
      end
    end

    function validateBehavior(self, behavior)
      if isa(behavior, 'nelson.mock.MethodCallBehavior') && strcmp(behavior.Matcher, 'unspecified')
        error('mocking:ambiguousMethodCallSpecification', 'Ambiguous method call specification. Use withExactInputs or withAnyInputs.');
      end
    end
  end
end
