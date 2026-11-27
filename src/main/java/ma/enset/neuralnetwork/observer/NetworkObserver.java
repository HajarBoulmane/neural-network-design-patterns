package ma.enset.neuralnetwork.observer;
import ma.enset.neuralnetwork.state.NetworkState;
public interface NetworkObserver { void onStateChanged(NetworkState state); }
