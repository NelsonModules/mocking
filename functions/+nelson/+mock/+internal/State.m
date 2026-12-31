%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef State < handle
  properties
    Methods = {}
    Properties = {}
    Events = {}
    Strict = false
    Rules = {}
    History = {}
    StoredValues = struct()
    DefaultValues = struct()
    Order = 0
  end

  methods
    function obj = State(methods, properties, events, strict, defaults)
      obj.Methods = methods;
      obj.Properties = properties;
      obj.Events = events;
      obj.Strict = strict;
      obj.DefaultValues = defaults;
    end

    function addRule(obj, behavior, action)
      rule = struct();
      rule.kind = behavior.Kind;
      rule.name = behavior.Name;
      rule.matcher = behavior.Matcher;
      rule.inputs = behavior.Inputs;
      rule.nargout = behavior.ExpectedNargout;
      rule.action = action;
      obj.Rules{end + 1} = rule;
    end

    function varargout = invoke(obj, name, args, requestedNargout)
      if requestedNargout == 0
        obj.invokeNoOutputs(name, args);
        return
      end
      obj.requireMember(name, obj.Methods, 'method');
      record = obj.record('method', name, args, requestedNargout, []);
      rule = obj.findRule('method', name, args, requestedNargout);
      if isempty(rule)
        if obj.Strict
          obj.fail(sprintf(_('Unexpected method call: %s.'), name));
        end
        varargout = obj.emptyOutputs(requestedNargout);
        return
      end
      try
        active = rule.action.select();
        obj.validateSelectedActionOutputs(active, requestedNargout);
        [varargout{1:requestedNargout}] = obj.applySelectedAction(active, args, requestedNargout, name);
      catch ex
        obj.markError(record, ex);
        rethrow(ex);
      end
    end

    function validateInvokeOutputs(obj, name, args, requestedNargout)
      if requestedNargout == 0
        return
      end
      rule = obj.findRule('method', name, args, requestedNargout);
      if isempty(rule)
        return
      end
      active = rule.action.peek();
      obj.validateSelectedActionOutputs(active, requestedNargout);
    end

    function invokeNoOutputs(obj, name, args)
      obj.requireMember(name, obj.Methods, 'method');
      record = obj.record('method', name, args, 0, []);
      rule = obj.findRule('method', name, args, 0);
      if isempty(rule)
        if obj.Strict
          obj.fail(sprintf(_('Unexpected method call: %s.'), name));
        end
        return
      end
      try
        active = rule.action.select();
        obj.applySelectedActionNoOutputs(active, args, name);
      catch ex
        obj.markError(record, ex);
        rethrow(ex);
      end
    end

    function value = getProperty(obj, name)
      obj.requireMember(name, obj.Properties, 'property');
      record = obj.record('propertyGet', name, {}, 1, []);
      rule = obj.findRule('propertyGet', name, {}, 1);
      if isempty(rule)
        if isfield(obj.StoredValues, name)
          value = obj.StoredValues.(name);
          return
        end
        if isfield(obj.DefaultValues, name)
          value = obj.DefaultValues.(name);
          return
        end
        if obj.Strict
          obj.fail(sprintf(_('Unexpected property get: %s.'), name));
        end
        value = [];
        return
      end
      try
        active = rule.action.select();
        obj.validateSelectedActionOutputs(active, 1);
        value = obj.applySelectedAction(active, {}, 1, name);
      catch ex
        obj.markError(record, ex);
        rethrow(ex);
      end
    end

    function setProperty(obj, name, value)
      obj.requireMember(name, obj.Properties, 'property');
      record = obj.record('propertySet', name, {value}, 0, value);
      rule = obj.findRule('propertySet', name, {value}, 0);
      if isempty(rule)
        if obj.Strict
          obj.fail(sprintf(_('Unexpected property set: %s.'), name));
        end
        obj.StoredValues.(name) = value;
        return
      end
      try
        active = rule.action.select();
        obj.applySelectedAction(active, {value}, 0, name);
      catch ex
        obj.markError(record, ex);
        rethrow(ex);
      end
    end

    function history = historyArray(obj)
      values = obj.History;
      if isempty(values)
        history = nelson.mock.InteractionHistory.empty();
        return
      end
      history = nelson.mock.InteractionHistory(values{1});
      for k = 2:numel(values)
        history(k) = nelson.mock.InteractionHistory(values{k});
      end
    end

    function clearHistory(obj)
      obj.History = {};
      obj.Order = 0;
    end

    function count = countMatches(obj, behavior, constraint)
      count = 0;
      for k = 1:numel(obj.History)
        item = obj.History{k};
        if obj.matchesHistory(item, behavior)
          if nargin < 3 || isempty(constraint) || constraint.accepts(item)
            count = count + 1;
          end
        end
      end
    end

    function tf = sequenceOccurred(obj, behaviors, respectingOrder)
      tf = true;
      lastOrder = 0;
      for b = 1:numel(behaviors)
        if iscell(behaviors)
          behavior = behaviors{b};
        else
          behavior = behaviors(b);
        end
        found = false;
        for k = 1:numel(obj.History)
          item = obj.History{k};
          if respectingOrder && item.Order <= lastOrder
            continue
          end
          if obj.matchesHistory(item, behavior)
            found = true;
            lastOrder = item.Order;
            break
          end
        end
        if ~found
          tf = false;
          return
        end
      end
    end
  end

  methods (Access = private)
    function requireMember(obj, name, list, kind)
      if any(strcmp(list, name))
        return
      end
      if strcmp(kind, 'method')
        obj.fail(sprintf(_('Unknown method: %s.'), name));
      end
      obj.fail(sprintf(_('Unknown property: %s.'), name));
    end

    function record = record(obj, kind, name, args, requestedNargout, value)
      obj.Order = obj.Order + 1;
      record = struct();
      record.Type = kind;
      record.Name = name;
      record.Inputs = args;
      record.Nargout = requestedNargout;
      record.Value = value;
      record.Error = [];
      record.Order = obj.Order;
      obj.History{end + 1} = record;
    end

    function markError(obj, record, ex)
      for k = numel(obj.History):-1:1
        if obj.History{k}.Order == record.Order
          item = obj.History{k};
          item.Error = ex;
          obj.History{k} = item;
          return
        end
      end
    end

    function rule = findRule(obj, kind, name, args, requestedNargout)
      rule = [];
      for k = numel(obj.Rules):-1:1
        candidate = obj.Rules{k};
        if ~strcmp(candidate.kind, kind) || ~strcmp(candidate.name, name)
          continue
        end
        if ~isempty(candidate.nargout) && candidate.nargout ~= requestedNargout
          continue
        end
        if strcmp(candidate.matcher, 'any') || isequaln(candidate.inputs, args)
          rule = candidate;
          return
        end
      end
    end

    function varargout = applySelectedAction(obj, active, args, requestedNargout, name)
      switch active.Kind
        case 'assignOutputs'
          values = active.Outputs;
          varargout = obj.outputsFromValues(values, requestedNargout);
        case 'throwException'
          active.throw();
        case 'invoke'
          if requestedNargout == 0
            feval(active.FunctionHandle, args{:});
          elseif requestedNargout == 1
            value = feval(active.FunctionHandle, args{:});
            varargout = {value};
          else
            values = cell(1, requestedNargout);
            [values{1:requestedNargout}] = feval(active.FunctionHandle, args{:});
            varargout = values;
          end
        case 'doNothing'
          varargout = obj.emptyOutputs(requestedNargout);
        case 'storeValue'
          if ~isempty(args)
            obj.StoredValues.(name) = args{1};
          end
          varargout = obj.emptyOutputs(requestedNargout);
        case 'returnStoredValue'
          if isfield(obj.StoredValues, name)
            varargout = obj.outputsFromValues({obj.StoredValues.(name)}, requestedNargout);
          elseif isfield(obj.DefaultValues, name)
            varargout = obj.outputsFromValues({obj.DefaultValues.(name)}, requestedNargout);
          else
            varargout = obj.emptyOutputs(requestedNargout);
          end
        otherwise
          obj.fail(sprintf(_('Unknown mock action: %s.'), active.Kind));
      end
    end

    function applySelectedActionNoOutputs(obj, active, args, name)
      switch active.Kind
        case 'assignOutputs'
          return
        case 'throwException'
          active.throw();
        case 'invoke'
          feval(active.FunctionHandle, args{:});
        case 'doNothing'
          return
        case 'storeValue'
          if ~isempty(args)
            obj.StoredValues.(name) = args{1};
          end
        case 'returnStoredValue'
          return
        otherwise
          obj.fail(sprintf(_('Unknown mock action: %s.'), active.Kind));
      end
    end

    function validateSelectedActionOutputs(obj, active, requestedNargout)
      if strcmp(active.Kind, 'assignOutputs') && requestedNargout > numel(active.Outputs)
        error('Nelson:unassignedOutputs', _('Mock action did not assign all requested output arguments.'));
      end
    end

    function values = outputsFromValues(obj, source, requestedNargout)
      count = min(numel(source), requestedNargout);
      values = cell(1, count);
      for k = 1:count
        values{k} = source{k};
      end
    end

    function values = emptyOutputs(obj, requestedNargout)
      values = cell(1, requestedNargout);
      for k = 1:requestedNargout
        values{k} = [];
      end
    end

    function tf = matchesHistory(obj, item, behavior)
      tf = strcmp(item.Type, behavior.Kind) && strcmp(item.Name, behavior.Name);
      if ~tf
        return
      end
      if ~isempty(behavior.ExpectedNargout) && item.Nargout ~= behavior.ExpectedNargout
        tf = false;
        return
      end
      if strcmp(behavior.Matcher, 'exact')
        tf = isequaln(item.Inputs, behavior.Inputs);
      end
    end

    function fail(obj, message)
      error('mocking:unexpectedInteraction', message);
    end
  end
end
