import cluster from "node:cluster";
import { runPrimary } from "./primary.js";
import { runWorker } from "./worker.js";

export function startCluster (): void
{
    if ( cluster.isPrimary )
    {
        runPrimary();
    } else
    {
        void runWorker();
    }
}