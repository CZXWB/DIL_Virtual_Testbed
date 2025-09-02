function scaleSteering(block)
    setup(block);
end

function setup(block)
    block.NumInputPorts  = 1;
    block.NumOutputPorts = 1;

    block.SetPreCompInpPortInfoToDynamic;
    block.SetPreCompOutPortInfoToDynamic;

    block.InputPort(1).Dimensions = 1;
    block.InputPort(1).DatatypeID = 0; % double
    block.InputPort(1).Complexity = 'Real';
    block.InputPort(1).DirectFeedthrough = true;

    block.OutputPort(1).Dimensions = 1;
    block.OutputPort(1).DatatypeID = 0; % double
    block.OutputPort(1).Complexity = 'Real';

    block.SampleTimes = [0.01 0];  % 100 Hz
    block.SimStateCompliance = 'DefaultSimState';

    % ❗❗正确定义回调函数
    block.RegBlockMethod('PostPropagationSetup', @DoPostPropSetup);
    block.RegBlockMethod('InitializeConditions', @InitConditions);
    block.RegBlockMethod('Outputs', @Output);
    block.RegBlockMethod('Update', @Update);
end

function DoPostPropSetup(block)
    block.NumDworks = 1;

    block.Dwork(1).Name = 'steeringAngle';
    block.Dwork(1).Dimensions = 1;
    block.Dwork(1).DatatypeID = 0; % double
    block.Dwork(1).Complexity = 'Real';
    block.Dwork(1).UsedAsDiscState = true;
end

function InitConditions(block)
    block.Dwork(1).Data = 0;  % 初始方向角为 0
end

function Output(block)
    block.OutputPort(1).Data = block.Dwork(1).Data;
end

function Update(block)
    input_norm = block.InputPort(1).Data;
    steering = block.Dwork(1).Data;

    minAngle = -30;
    maxAngle = 30;
    returnSpeed = 60;  % deg/sec
    dt = 0.01;

    if abs(input_norm) > 0.01
        % 有输入时，直接映射
        steering = ((input_norm + 1)/2)*(maxAngle - minAngle) + minAngle;
    else
        % 自动回正
        if abs(steering) > returnSpeed * dt
            steering = steering - sign(steering) * returnSpeed * dt;
        else
            steering = 0;
        end
    end

    block.Dwork(1).Data = steering;
end
