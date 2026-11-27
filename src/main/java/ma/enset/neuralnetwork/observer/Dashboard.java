package ma.enset.neuralnetwork.observer;
import ma.enset.neuralnetwork.state.NetworkState;
public class Dashboard implements NetworkObserver {
 public void onStateChanged(NetworkState s){System.out.println("[DASHBOARD] State: "+s.name());}
}
