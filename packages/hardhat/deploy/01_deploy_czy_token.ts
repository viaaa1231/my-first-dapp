import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";
import { Contract } from "ethers";

const deployCZYToken: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  // 获取部署者账户
  const { deployer } = await hre.getNamedAccounts();
  const { deploy } = hre.deployments;

  // 部署合约，构造函数参数为代币名称和符号（可自定义）
  await deploy("CZYToken", {
    from: deployer,
    args: ["CZY Token", "CZY"], // 代币名称和符号
    log: true,
    autoMine: true, // 本地网络自动挖矿加速部署
  });

  // 部署后验证合约（可选）
  const czyToken = await hre.ethers.getContract<Contract>("CZYToken", deployer);
  console.log("CZYToken 部署地址:", await czyToken.getAddress());
};

export default deployCZYToken;
deployCZYToken.tags = ["CZYToken"]; // 标签用于单独部署
